require "test_helper"

# Scenarios computed by hand. Prices: gold 100 USD/g (Nisab 85 g = 8,500),
# silver 1 USD/g (Nisab 595 g = 595). Rate 2.5%.
class Zakat::CalculatorTest < ActiveSupport::TestCase
  OUNCE = BigDecimal("31.1034768")

  setup do
    # The scenarios are written for 2026-12-04 as "today"; freeze the clock so
    # they do not turn into past-date (balance history) cases on later days.
    travel_to Date.new(2026, 12, 4)
    @date = Date.new(2026, 12, 4)
    @user = users(:empty)
    @family = families(:empty)
    stub_prices(gold: 100, silver: 1)
  end

  def stub_prices(gold:, silver:)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    { "XAU" => gold, "XAG" => silver }.each do |code, per_gram|
      next if per_gram.nil?

      ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: code, to: "USD"))
                  .returns(OpenStruct.new(rate: per_gram * OUNCE, date: @date))
    end
  end

  def profile_for(methodology, nisab_basis: "gold", base: nil, overrides: {}, choices: {})
    Zakat::Profile.create!(user: @user, family: @family, currency: "USD", methodology: methodology, nisab_basis: nisab_basis,
                           custom_base_methodology: base, rule_overrides: overrides, scholar_choices: choices)
  end

  def cash_account(amount, currency: "USD", name: "Checking")
    @family.accounts.create!(name: name, balance: amount, currency: currency, owner: @user, accountable: Depository.new(subtype: "checking"))
  end

  def manual(profile, **attrs)
    profile.manual_assets.create!({ currency: "USD" }.merge(attrs))
  end

  def calculate(profile, hawl_start: nil, **overrides)
    Zakat::Calculator.new(profile, date: @date, hawl_start: hawl_start, overrides: overrides).result
  end

  def line(result, name)
    result.lines.find { |l| l.name == name }
  end

  test "Hanafi: jewellery counts, debts are deducted in full" do
    profile = profile_for("hanafi")
    cash_account(10_000)
    manual(profile, name: "Bangles", kind: "gold", weight_grams: 20, purity: 0.75, usage: "personal_jewelry")
    manual(profile, name: "Owed to a friend", kind: "short_term_debt", amount: 1_000)

    result = calculate(profile)

    assert_equal BigDecimal(1_500), line(result, "Bangles").zakatable
    assert_equal :jewelry_zakatable, line(result, "Bangles").reason
    assert_equal "jewelry_personal_use", line(result, "Bangles").rule
    assert_equal BigDecimal(11_500), result.total_assets
    assert_equal BigDecimal(1_000), result.total_deductions
    assert_equal BigDecimal(10_500), result.net_wealth
    assert_equal BigDecimal(8_500), result.nisab
    assert result.above_nisab
    assert_equal BigDecimal("262.5"), result.zakat_due
    assert result.complete?
  end

  test "Maliki: worn jewellery is exempt and a waiting trader's goods wait for the sale" do
    profile = profile_for("maliki")
    cash_account(10_000)
    manual(profile, name: "Bangles", kind: "gold", weight_grams: 20, purity: 0.75, usage: "personal_jewelry")
    manual(profile, name: "Stock in the warehouse", kind: "business_inventory", amount: 2_000, usage: "trade_waiting")
    manual(profile, name: "Owed to a friend", kind: "short_term_debt", amount: 1_000)

    result = calculate(profile)

    assert_not line(result, "Bangles").included
    assert_equal :jewelry_exempt, line(result, "Bangles").reason
    assert_equal :trade_waiting_on_sale, line(result, "Stock in the warehouse").reason
    assert_equal BigDecimal(10_000), result.total_assets
    assert_equal BigDecimal(9_000), result.net_wealth
    assert_equal BigDecimal(225), result.zakat_due
  end

  test "Shafi'i: gold, silver and money are tested separately and debts are not deducted" do
    profile = profile_for("shafii")
    cash_account(5_000)
    manual(profile, name: "Coins", kind: "gold", weight_grams: 50, purity: 1)
    manual(profile, name: "Silver bar", kind: "silver", weight_grams: 300, purity: 1)
    manual(profile, name: "Owed to a friend", kind: "short_term_debt", amount: 1_000)

    result = calculate(profile)

    assert_equal 0, result.total_deductions
    assert_equal({ money: 5_000, gold: 5_000, silver: 300 }, result.pools.to_h { |pool| [ pool.key, pool.total.to_i ] })
    assert result.pools.none?(&:above_nisab)
    assert_equal 0, result.zakat_due

    # The same wealth combined (Hanafi) is above Nisab.
    hanafi = calculate(profile, rules: Zakat::Rulebook.current.resolve("hanafi"))
    assert_equal BigDecimal(9_300), hanafi.net_wealth
    assert_equal BigDecimal("232.5"), hanafi.zakat_due
  end

  test "Shafi'i: a pool above its own Nisab pays on that pool alone" do
    profile = profile_for("shafii")
    cash_account(5_000)
    manual(profile, name: "Coins", kind: "gold", weight_grams: 100, purity: 1)

    result = calculate(profile)

    gold = result.pools.find { |pool| pool.key == :gold }
    assert gold.above_nisab
    assert_equal BigDecimal(250), result.zakat_due
  end

  test "Hanbali: money acquired during the Hawl starts its own Hawl, so only the lowest balance counts" do
    profile = profile_for("hanbali")
    account = cash_account(10_000)
    start = Date.new(2026, 2, 18)
    account.balances.create!(date: start - 1, balance: 9_000, currency: "USD", start_cash_balance: 9_000)
    account.balances.create!(date: start + 40, balance: 7_000, currency: "USD", start_cash_balance: 7_000)
    manual(profile, name: "Index fund", kind: "stocks", amount: 3_000)
    manual(profile, name: "Car loan", kind: "long_term_debt", amount: 2_000)
    manual(profile, name: "Bonus", kind: "cash", amount: 4_000, acquired_on: start + 100)

    result = calculate(profile, hawl_start: start)

    checking = line(result, "Checking")
    assert_equal [ BigDecimal(7_000), :cash_separate_hawl, true ], [ checking.zakatable, checking.reason, checking.approximation ]
    assert_equal :acquired_separate_hawl, line(result, "Bonus").reason
    assert_equal :market_value, line(result, "Index fund").reason
    assert_equal BigDecimal(8_000), result.net_wealth
    # F-APP-08: money acquired during the Hawl has its own Hawl for the amount
    # but still counts toward Nisab. Owned today: 10,000 checking + 4,000 bonus
    # + 3,000 fund - 2,000 loan = 15,000 >= 8,500, so the matured 8,000 is due
    # (the old expectation, "8,000 is below Nisab", left the young money out).
    assert result.above_nisab, "15,000 owned today is above the gold Nisab of 8,500"
    # @date (2026-12-04) is before the anniversary (2027-02-08): nothing is due
    # yet (F-APP-01); 8,000 x 2.5% = 200 is the projection.
    assert_equal :hawl_not_completed, result.status
    assert_nil result.zakat_due
    assert_equal BigDecimal(200), result.projected_zakat_due

    silver = calculate(profile, hawl_start: start, nisab_basis: "silver")
    assert_equal BigDecimal(595), silver.nisab
    assert_nil silver.zakat_due
    assert_equal BigDecimal(200), silver.projected_zakat_due

    @date = Date.new(2027, 2, 8)
    stub_prices(gold: 100, silver: 1)
    on_anniversary = Zakat::Calculator.new(profile, date: @date, hawl_start: start, overrides: { continuity: nil }).result
    assert_equal :due, on_anniversary.status
    assert_equal BigDecimal(200), on_anniversary.zakat_due
  end

  test "separate Hawl: the part above the lowest balance is labelled per school" do
    start = Date.new(2026, 2, 18)
    account = cash_account(10_000)
    account.balances.create!(date: start - 1, balance: 9_000, currency: "USD", start_cash_balance: 9_000)
    account.balances.create!(date: start + 40, balance: 7_000, currency: "USD", start_cash_balance: 7_000)
    profile = profile_for("maliki")
    no_continuity = { continuity: nil }

    { "maliki" => :not_yet_due, "shafii" => :advance_payment, "hanbali" => :advance_payment }.each do |school, kind|
      result = calculate(profile, hawl_start: start, rules: Zakat::Rulebook.current.resolve(school), methodology: school, **no_continuity)
      checking = line(result, "Checking")

      assert_equal [ BigDecimal(7_000), true ], [ checking.zakatable, checking.approximation ], school
      assert_equal [ BigDecimal(3_000), kind ], [ checking.deferred, checking.deferred_kind ], school
    end

    palestine = calculate(profile, hawl_start: start, rules: Zakat::Rulebook.current.resolve("palestine"), methodology: "palestine", **no_continuity)
    checking = line(palestine, "Checking")
    assert_equal [ BigDecimal(10_000), :cash_join_hawl_palestine ], [ checking.zakatable, checking.reason ]
    assert_equal [ BigDecimal(3_000), :advance_included ], [ checking.deferred, checking.deferred_kind ]

    hanafi = calculate(profile, hawl_start: start, rules: Zakat::Rulebook.current.resolve("hanafi"), methodology: "hanafi", **no_continuity)
    assert_equal [ :cash_join_hawl, nil ], [ line(hanafi, "Checking").reason, line(hanafi, "Checking").deferred ]
  end

  test "Hanafi: money acquired during the Hawl joins it" do
    profile = profile_for("hanafi")
    cash_account(10_000)
    start = Date.new(2026, 2, 18)
    manual(profile, name: "Bonus", kind: "cash", amount: 4_000, acquired_on: start + 100)

    result = calculate(profile, hawl_start: start)

    assert_equal BigDecimal(14_000), result.total_assets
    assert_equal :cash_join_hawl, line(result, "Checking").reason
  end

  test "custom: deducting only what falls due this year, starting from Hanafi" do
    profile = profile_for("custom", base: "hanafi", overrides: { "debt_deduction" => "due_within_year" })
    cash_account(20_000)
    manual(profile, name: "Mortgage", kind: "long_term_debt", amount: 50_000, due_within_year_amount: 6_000)
    manual(profile, name: "Card", kind: "short_term_debt", amount: 1_000)

    result = calculate(profile)
    assert_equal BigDecimal(7_000), result.total_deductions
    assert_equal BigDecimal(13_000), result.net_wealth
    assert_equal BigDecimal(325), result.zakat_due

    hanafi = calculate(profile, rules: Zakat::Rulebook.current.resolve("hanafi"))
    assert_equal 0, hanafi.net_wealth
    assert_equal 0, hanafi.zakat_due
  end

  test "below Nisab nothing is due" do
    profile = profile_for("hanafi")
    cash_account(8_499)

    result = calculate(profile)

    assert_not result.above_nisab
    assert_equal 0, result.zakat_due
    assert result.complete?
  end

  test "mixed currencies are converted, and a missing rate is listed, never counted 1:1" do
    profile = profile_for("hanafi", nisab_basis: "silver")
    cash_account(1_000, currency: "EUR", name: "Euro account")
    cash_account(1_000, currency: "GBP", name: "Pound account")
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "EUR", to: "USD")).returns(OpenStruct.new(rate: BigDecimal("1.1"), date: @date))

    result = calculate(profile)

    assert_equal BigDecimal(1_100), line(result, "Euro account").zakatable
    assert_not line(result, "Pound account").included
    assert_equal :no_rate, line(result, "Pound account").reason
    assert_equal BigDecimal(1_100), result.total_assets
    assert_includes result.missing.map(&:key), :conversion
    assert result.blocking_missing?
    assert_not result.complete?
  end

  test "a missing metal price leaves the Nisab and the amount due unknown" do
    stub_prices(gold: nil, silver: nil)
    profile = profile_for("hanafi")
    cash_account(50_000)

    result = calculate(profile)

    assert_nil result.nisab
    assert_nil result.zakat_due
    assert_equal [ :price ], result.missing.map(&:key)
    assert_not result.complete?
  end

  test "a shared account counts at the member's 50% share" do
    member = users(:family_member)
    profile = Zakat::Profile.create!(user: member, family: member.family, currency: "USD", methodology: "hanbali", nisab_basis: "silver")
    profile.account_settings.create!(account: accounts(:depository), ownership_ratio: 0.5)

    result = calculate(profile)

    checking = line(result, accounts(:depository).name)
    assert_equal BigDecimal(2_500), checking.zakatable
    assert_equal :not_your_share, line(result, accounts(:credit_card).name).reason
    assert_equal BigDecimal("62.5"), result.zakat_due
  end

  test "never assumes an asset is Zakatable" do
    profile = profile_for("hanafi")
    @family.accounts.create!(name: "Home", balance: 300_000, currency: "USD", owner: @user, accountable: Property.new(subtype: "single_family_home"))
    @family.accounts.create!(name: "Car", balance: 20_000, currency: "USD", owner: @user, accountable: Vehicle.new)
    @family.accounts.create!(name: "Shop", balance: 90_000, currency: "USD", owner: @user, accountable: Property.new(subtype: "commercial"))
    @family.accounts.create!(name: "Art", balance: 5_000, currency: "USD", owner: @user, accountable: OtherAsset.new)
    pension = @family.accounts.create!(name: "401k", balance: 40_000, currency: "USD", owner: @user, accountable: Investment.new(subtype: "401k"))

    result = calculate(profile)

    assert_equal 0, result.total_assets
    assert_equal :personal_use, line(result, "Home").reason
    assert_equal :personal_use, line(result, "Car").reason
    assert_equal :not_classified, line(result, "Shop").reason
    assert_equal :not_classified, line(result, "Art").reason
    assert_equal :needs_confirmation, line(result, "401k").reason
    assert_equal %w[401k Art Shop], result.missing.map(&:name).sort

    profile.account_settings.create!(account: pension, treatment: "include")
    assert_equal BigDecimal(40_000), calculate(profile.reload).total_assets
  end

  test "trade intent makes property trade goods" do
    profile = profile_for("hanafi")
    shop = @family.accounts.create!(name: "Shop", balance: 90_000, currency: "USD", owner: @user, accountable: Property.new(subtype: "commercial"))
    profile.account_settings.create!(account: shop, intent: "trade")

    result = calculate(profile.reload)

    assert_equal :trade_goods, line(result, "Shop").reason
    assert_equal BigDecimal(2_250), result.zakat_due
  end

  # Money owed to the member was a scholar choice under rulebook v1; v2 rules
  # on it (receivables), so this uses a question v2 still does not cover.
  test "questions the rulebook does not cover follow the member's choice" do
    profile = profile_for("hanafi", nisab_basis: "silver")
    @family.accounts.create!(name: "Child's 529", balance: 1_000, currency: "USD", owner: @user, accountable: Investment.new(subtype: "529_plan"))

    undecided = calculate(profile)
    assert_equal :awaiting_your_choice, line(undecided, "Child's 529").reason
    assert_includes undecided.missing.map(&:key), :scholar_choice

    profile.update!(scholar_choices: { "minor_accounts" => "include" })
    decided = calculate(profile)
    assert_equal :scholar_choice, line(decided, "Child's 529").rule
    assert_equal BigDecimal(25), decided.zakat_due
  end

  test "receivables follow the rulebook: expected debts by rule, doubtful and dead ones excluded" do
    hanafi = profile_for("hanafi", nisab_basis: "silver")
    manual(hanafi, name: "Loan to my brother", kind: "receivable", amount: 1_000, collectability: "expected")
    manual(hanafi, name: "Old customer", kind: "receivable", amount: 500, collectability: "doubtful")
    manual(hanafi, name: "Bankrupt firm", kind: "receivable", amount: 700, collectability: "dead")

    result = calculate(hanafi)
    assert_equal [ true, "receivables", :receivable_annual ], line(result, "Loan to my brother").then { |l| [ l.included, l.rule, l.reason ] }
    assert_equal [ false, :receivable_doubtful ], line(result, "Old customer").then { |l| [ l.included, l.reason ] }
    assert_equal [ false, :receivable_dead ], line(result, "Bankrupt firm").then { |l| [ l.included, l.reason ] }
    assert_empty result.missing
    assert_equal BigDecimal(25), result.zakat_due

    maliki = calculate(hanafi, rules: Zakat::Rulebook.current.resolve("maliki"))
    assert_equal [ false, :receivable_on_receipt ], line(maliki, "Loan to my brother").then { |l| [ l.included, l.reason ] }
  end

  test "restricted funds: palestine excludes them until received; the schools need the member's choice" do
    profile = profile_for("palestine")
    cash_account(9_000)
    @family.accounts.create!(name: "Pension", balance: 50_000, currency: "USD", owner: @user, accountable: Investment.new(subtype: "401k"))

    result = calculate(profile)
    assert_equal [ false, "restricted_funds", :restricted_on_receipt ], line(result, "Pension").then { |l| [ l.included, l.rule, l.reason ] }
    assert_empty result.missing, "excluded until received is not missing information"
    assert_equal BigDecimal(225), result.zakat_due

    %w[hanafi maliki shafii hanbali].each do |school|
      schooled = calculate(profile, rules: Zakat::Rulebook.current.resolve(school), methodology: school)
      assert_equal :needs_confirmation, line(schooled, "Pension").reason, school
      assert_includes schooled.missing.map(&:key), :confirm_restricted, school
      assert_equal :missing_information, schooled.status, school
    end

    chosen = calculate(profile, rules: Zakat::Rulebook.current.resolve("hanafi", overrides: { "restricted_funds" => "annual_accessible_value" }))
    assert_equal [ true, :restricted_accessible_value ], line(chosen, "Pension").then { |l| [ l.included, l.reason ] }
    assert_empty chosen.missing
  end

  test "simulation overrides change the result without writing anything" do
    profile = profile_for("hanafi")
    account = cash_account(10_000)
    extra = Zakat::AssetCollector::Item.new(key: "sim:1", source: :simulation, name: "Inheritance", category: :cash, side: :asset,
                                            value: BigDecimal(5_000), share: BigDecimal(1), treatment: "auto")

    assert_no_difference [ "Zakat::Calculation.count", "Zakat::ManualAsset.count", "Zakat::AccountSetting.count" ] do
      result = calculate(profile, item_values: { "account:#{account.id}" => 2_000 }, extra_items: [ extra ], prices: { gold: 50 })
      assert_equal BigDecimal(7_000), result.total_assets
      assert_equal BigDecimal(4_250), result.nisab
      assert_equal BigDecimal(175), result.zakat_due
    end
  end

  test "steps go from total assets to the amount due" do
    profile = profile_for("hanafi")
    cash_account(10_000)

    steps = calculate(profile).steps

    assert_equal %w[total_assets deductions net nisab rate due], steps.map { |step| step[:key] }
    assert_equal BigDecimal(250), steps.last[:amount]
    assert_equal "live", steps.find { |step| step[:key] == "nisab" }[:price_source]
  end
end
