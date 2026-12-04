require "test_helper"

# Golden scenarios from the research (3_Tests/ZAKAT_GOLDEN_TEST_CASES.json,
# policy ps_local_v1 = methodology palestine) and the table in point 9 of
# the agent addendum. Synthetic prices: gold 100 USD per fine gram, so the
# gold Nisab (85 g) is 8,500; silver 1 USD per gram. Only scenarios whose
# inputs the app models are ported. The research dates (as of 2025-12-21,
# Hawl from 2025-01-01) are kept; the anniversary is the app's Hijri one.
class Zakat::GoldenScenariosTest < ActiveSupport::TestCase
  OUNCE = BigDecimal("31.1034768")
  SCHOOLS = %w[palestine hanafi maliki shafii hanbali].freeze

  setup do
    @user = users(:empty)
    @family = families(:empty)
    @start = Date.new(2025, 1, 1)
    @date = Zakat::HijriDate.from_date(@start).next_year.to_date
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    { "XAU" => 100, "XAG" => 1 }.each do |code, per_gram|
      ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: code, to: "USD"))
                  .returns(OpenStruct.new(rate: per_gram * OUNCE, date: @date))
    end
    store_synthetic_metal_prices(start_on: @start - 30, end_on: @date)
  end

  # One profile per methodology; accounts belong to the family and stay,
  # manual items and account settings belong to the profile and are made in
  # the block.
  def calculate(school, overrides: {}, hawl: false)
    Zakat::Profile.where(user: @user).destroy_all
    profile = Zakat::Profile.create!(user: @user, family: @family, currency: "USD", methodology: school, nisab_basis: "gold",
                                     rule_overrides: overrides, hawl_start_on: (@start if hawl))
    yield profile if block_given?
    Zakat::Calculator.new(profile.reload, date: @date, hawl_start: (@start if hawl)).result
  end

  # An account held from before the Hawl: its balance is recorded the day
  # before the start, since a past date is valued from the balance history.
  def cash_account(amount, currency: "USD", name: "Checking", history: true)
    @family.accounts.create!(name: name, balance: amount, currency: currency, owner: @user, accountable: Depository.new(subtype: "checking")).tap do |account|
      balance(account, @start - 1, amount) if history
    end
  end

  def balance(account, date, amount)
    account.balances.create!(date: date, balance: amount, currency: account.currency, start_cash_balance: amount)
  end

  # Cash held from the start of the Hawl, with the given changes after it.
  def history_account(amount, changes = {})
    cash_account(changes.values.last || amount, history: false).tap do |account|
      balance(account, @start - 1, amount)
      changes.each { |date, value| balance(account, date, value) }
    end
  end

  def manual(profile, **attrs)
    profile.manual_assets.create!({ currency: "USD" }.merge(attrs))
  end

  def assert_outcomes(expected, overrides: {}, hawl: false, &block)
    expected.each do |school, (status, due)|
      result = calculate(school, overrides: overrides, hawl: hawl, &block)
      assert_equal status, result.status, school
      if result.definitive?
        assert_equal BigDecimal(due.to_s), result.zakat_due, school unless due.nil?
      else
        assert_nil result.zakat_due, "#{school}: #{status} carries no amount owed"
      end
    end
  end

  def every_school(status, due)
    SCHOOLS.index_with { [ status, due ] }
  end

  test "G01: cash above both thresholds" do
    cash_account(20_000)
    assert_outcomes every_school(:due, 500)
  end

  test "G02: cash between the silver and the gold Nisab, gold basis" do
    cash_account(3_000)
    assert_outcomes every_school(:below_nisab, 0)
  end

  test "G04: mixed-purity gold held as savings, 92.5 g fine" do
    assert_outcomes every_school(:due, "231.25") do |profile|
      manual(profile, name: "18K bars", kind: "gold", weight_grams: 100, purity: 0.75, usage: "investment")
      manual(profile, name: "21K coins", kind: "gold", weight_grams: 20, purity: 0.875, usage: "investment")
    end
  end

  test "G05 / addendum row 1: a ten-day dip to 8,000 breaks every Hawl but the Hanafi one" do
    history_account(10_000, Date.new(2025, 6, 1) => 8_000, Date.new(2025, 6, 11) => 10_000)

    assert_outcomes every_school(:hawl_not_completed, nil).merge("hanafi" => [ :due, 250 ]), hawl: true
  end

  test "G06: five days at zero reset the Hawl under every methodology" do
    history_account(10_000, Date.new(2025, 6, 1) => 0, Date.new(2025, 6, 6) => 10_000)

    assert_outcomes every_school(:hawl_not_completed, nil), hawl: true
  end

  test "G10 / addendum row 4: worn jewellery, 100 g of 21K" do
    assert_outcomes every_school(:below_nisab, 0).merge("hanafi" => [ :due, "218.75" ]) do |profile|
      manual(profile, name: "Bangles", kind: "gold", weight_grams: 100, purity: 0.875, usage: "personal_jewelry")
    end
  end

  # Maliki: the research marks the surplus offset for expert review (range
  # 0 to 750); the app deducts Maliki debts in full and only notes the offset
  # order, so it gives below Nisab, as the addendum table expects.
  test "G12 / addendum row 2: mortgage 100,000 with 500 due now, cash 30,000" do
    cash_account(30_000)
    expected = { "palestine" => [ :due, "737.5" ], "hanafi" => [ :below_nisab, 0 ], "shafii" => [ :due, 750 ],
                 "maliki" => [ :below_nisab, 0 ], "hanbali" => [ :below_nisab, 0 ] }

    assert_outcomes expected do |profile|
      manual(profile, name: "Mortgage", kind: "long_term_debt", amount: 100_000, currently_due_amount: 500)
    end
  end

  # Maliki: research range 450 to 500 (surplus offset); the app deducts in full.
  test "G13 / addendum row 3: card 2,000 all due, cash 20,000" do
    cash_account(20_000)

    assert_outcomes every_school(:due, 450).merge("shafii" => [ :due, 500 ]) do |profile|
      manual(profile, name: "Card", kind: "short_term_debt", amount: 2_000, currently_due_amount: 2_000)
    end
  end

  # The research excludes the pension under every policy (v0.7 D3). Rulebook
  # v2 positions only palestine; the schools hold no position, so the app asks
  # the member (missing information) and gives 225 once on_receipt is chosen.
  test "G22 / addendum row 6: locked pension 50,000 and cash 9,000" do
    cash_account(9_000)
    pension = @family.accounts.create!(name: "Pension", balance: 50_000, currency: "USD", owner: @user, accountable: Investment.new(subtype: "401k"))
    balance(pension, @start - 1, 50_000)

    assert_outcomes({ "palestine" => [ :due, 225 ] })
    assert_outcomes (SCHOOLS - [ "palestine" ]).index_with { [ :missing_information, nil ] }
    assert_outcomes (SCHOOLS - [ "palestine" ]).index_with { [ :due, 225 ] }, overrides: { "restricted_funds" => "on_receipt" }
  end

  test "G24: joint account 30,000 at a confirmed 50% share" do
    joint = cash_account(30_000, name: "Joint")

    assert_outcomes every_school(:due, 375) do |profile|
      profile.account_settings.create!(account: joint, ownership_ratio: 0.5)
    end
  end

  test "G25: USD 5,000 and JOD 3,000 at a synthetic 1.41" do
    cash_account(5_000)
    cash_account(3_000, currency: "JOD", name: "Dinar account")
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "JOD", to: "USD")).returns(OpenStruct.new(rate: BigDecimal("1.41"), date: @date))

    assert_outcomes every_school(:due, "230.75")
  end

  test "G26 / G26b: a backdated expense that takes the cash below Nisab" do
    account = history_account(10_000)
    assert_outcomes every_school(:due, 250), hawl: true

    balance(account, Date.new(2025, 6, 1), 8_000)
    account.update!(balance: 8_000)
    # Hanafi checks both ends of the Hawl: the end, 8,000, is below Nisab.
    assert_outcomes every_school(:below_nisab, 0), hawl: true
  end

  test "G27 / G27b: deleting that expense returns the baseline" do
    account = history_account(10_000, Date.new(2025, 6, 1) => 8_000)
    assert_outcomes every_school(:below_nisab, 0), hawl: true

    account.balances.find_by!(date: Date.new(2025, 6, 1)).destroy!
    account.update!(balance: 10_000)
    assert_outcomes every_school(:due, 250), hawl: true
  end

  test "addendum row 5: gold 80 g of 24K and silver 550 g, gold basis" do
    assert_outcomes every_school(:due, "213.75").merge("shafii" => [ :below_nisab, 0 ]) do |profile|
      manual(profile, name: "Gold coins", kind: "gold", weight_grams: 80, purity: 1)
      manual(profile, name: "Silver bar", kind: "silver", weight_grams: 550, purity: 1)
    end
  end

  test "addendum row 7: cash 10,000 and an expected loan to a friend of 5,000" do
    cash_account(10_000)

    assert_outcomes every_school(:due, 375).merge("maliki" => [ :due, 250 ]) do |profile|
      manual(profile, name: "Loan to a friend", kind: "receivable", amount: 5_000, collectability: "expected")
    end
  end
end
