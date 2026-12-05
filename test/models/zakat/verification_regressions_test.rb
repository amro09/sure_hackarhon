require "test_helper"

# Regression tests for the findings of the Zakat verification (docs/zakat/
# ZAKAT_REPAIR_PROGRESS.md): F-APP-01..12, H-01..04, and the six cases that
# kill mutants M01, M11, M14, M22, M23 and M33, which the suite used to miss.
# Expected values are the independent oracle's (7_Mathematical_Verification),
# worked by hand in each comment. Prices are stored daily, as an import would.
class Zakat::VerificationRegressionsTest < ActiveSupport::TestCase
  START = Date.new(2025, 1, 1)
  ANNIVERSARY = Date.new(2025, 12, 21) # 1 Rajab 1446 -> 1 Rajab 1447 (tabular Hijri)
  SCHOOLS = %w[palestine hanafi maliki shafii hanbali].freeze

  setup do
    @user = users(:empty)
    @family = families(:empty)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    store_synthetic_metal_prices(start_on: Date.new(2023, 11, 1), end_on: Date.new(2026, 12, 31))
  end

  def profile_for(methodology, nisab_basis: "gold", hawl_start: START)
    Zakat::Profile.create!(user: @user, family: @family, currency: "USD", methodology: methodology, nisab_basis: nisab_basis, hawl_start_on: hawl_start)
  end

  # +series+: [[date, balance], ...]; the last value is the current balance.
  def account(series, name: "Checking", accountable: Depository.new(subtype: "checking"))
    record = @family.accounts.create!(name: name, balance: BigDecimal(series.last.last.to_s), currency: "USD", owner: @user, accountable: accountable)
    series.each do |day, value|
      record.balances.create!(date: day, balance: BigDecimal(value.to_s), currency: "USD", start_cash_balance: BigDecimal(value.to_s))
    end
    record
  end

  def flat(value) = [ [ START - 1, value ] ]

  def assess(profile, date: ANNIVERSARY, hawl_start: START)
    Zakat::Calculator.new(profile.reload, date: date, hawl_start: hawl_start).result
  end

  # The status/amount contract (F-APP-11, F-APP-12): an amount only for a
  # definitive status, and never a number next to a non-definitive one.
  def assert_contract(result)
    if result.status.in?(%i[due below_nisab])
      assert_not_nil result.zakat_due, "#{result.status} carries an amount"
      assert_equal 0, result.zakat_due if result.status == :below_nisab
    else
      assert_nil result.zakat_due, "#{result.status} must not carry an amount"
    end
    assert_includes Zakat::Calculator::STATUSES, result.status
  end

  # --- the six mutants the suite missed ---------------------------------------

  test "M01/M11: wealth exactly at Nisab all year is due in every school (>= on the day and in the scan)" do
    account(flat(8_500))
    SCHOOLS.each do |school|
      result = assess(profile_for(school))
      assert_equal :due, result.status, school
      assert_equal BigDecimal("212.5"), result.zakat_due, school # 8,500 x 2.5%
      assert_not result.continuity.broken?, "#{school}: equal to Nisab never breaks the Hawl"
      assert_contract(result)
      Zakat::Profile.where(user: @user).destroy_all
    end
  end

  test "M01: a cent below Nisab is not due" do
    account(flat("8499.99"))
    result = assess(profile_for("hanafi"))
    assert_equal :below_nisab, result.status
    assert_equal 0, result.zakat_due
  end

  test "M14: the anniversary of a restarted Hawl is Hijri, not 365 days" do
    account([ [ START - 1, 10_000 ], [ Date.new(2025, 1, 3), 5_000 ], [ Date.new(2025, 1, 5), 10_000 ] ])
    restart_anniversary = Date.new(2025, 12, 25) # Hijri anniversary of 2025-01-05; 365 days would be 2026-01-05
    result = assess(profile_for("palestine"), date: restart_anniversary)

    assert_equal Date.new(2025, 1, 3), result.continuity.broken_on
    assert_equal [ Date.new(2025, 1, 5), restart_anniversary, false ], result.continuity.completed.last
    assert_equal :due, result.status
    assert_equal BigDecimal(250), result.zakat_due
  end

  test "M22: the Nisab is compared unrounded (gold 100.006/g, Nisab 8,500.51, wealth 8,500.60)" do
    store_daily_rates(from: "XAU", start_on: Date.new(2024, 11, 1), end_on: ANNIVERSARY, per_gram: BigDecimal("100.006"))
    account(flat("8500.60"))
    result = assess(profile_for("palestine"))

    assert_equal BigDecimal("8500.51"), result.nisab.round(2)
    assert_equal :due, result.status
    assert_equal BigDecimal("212.52"), result.zakat_due # 212.515 half-up
  end

  test "M23: the final amount rounds half-up, not down (8,500.20 x 2.5% = 212.505)" do
    account(flat("8500.20"))
    result = assess(profile_for("palestine"))
    assert_equal BigDecimal("212.51"), result.zakat_due
  end

  test "M33: manual wealth counts in the Hawl scan only from its acquisition date" do
    account(flat(5_000))
    profile = profile_for("palestine")
    profile.manual_assets.create!(name: "Gift", kind: "cash", amount: 5_000, currency: "USD", acquired_on: Date.new(2025, 6, 1))
    result = assess(profile)

    # 5,000 until June (below Nisab); 10,000 from 2025-06-01, so the Hawl starts then.
    assert_equal Date.new(2025, 6, 1), result.continuity.effective_start_on
    assert_equal :hawl_not_completed, result.status
    assert_nil result.zakat_due
    assert_contract(result)
  end

  # --- F-APP findings -----------------------------------------------------------

  test "F-APP-01: before the anniversary nothing is due; the projection is separate" do
    account(flat(10_000))
    SCHOOLS.each do |school|
      result = assess(profile_for(school), date: Date.new(2025, 8, 1))
      assert_equal :hawl_not_completed, result.status, school
      assert_nil result.zakat_due, school
      assert_equal BigDecimal(250), result.projected_zakat_due, school
      assert_includes result.blockers, :hawl_not_completed
      Zakat::Profile.where(user: @user).destroy_all
    end
  end

  test "F-APP-02: Hanafi requires Nisab on the opening day" do
    account([ [ START - 1, 5_000 ], [ Date.new(2025, 3, 1), 10_000 ] ])
    result = assess(profile_for("hanafi"))

    assert_equal START, result.continuity.broken_on
    assert_equal Date.new(2025, 3, 1), result.continuity.effective_start_on
    assert_equal :hawl_not_completed, result.status
    assert_nil result.zakat_due
  end

  test "F-APP-03: an overdrawn account is not wealth; the overdraft is a debt" do
    account(flat(8_200))
    account(flat(-500), name: "Overdrawn")
    result = assess(profile_for("hanafi"))

    assert_equal BigDecimal(8_200), result.total_assets
    overdrawn = result.lines.find { |line| line.asset? && line.name == "Overdrawn" }
    assert_equal 0, overdrawn.value
    assert result.liability_lines.any? { |line| line.value == 500 }, "the overdraft is listed as a debt"
    assert_equal :below_nisab, result.status # 8,200 - 500 < 8,500
    assert_equal 0, result.zakat_due
  end

  test "F-APP-04: a joint debt's amount due now is scaled by the member's share" do
    account(flat(30_000))
    loan = account([ [ START - 1, 100_000 ] ], name: "Joint loan", accountable: Loan.new)
    profile = profile_for("palestine")
    profile.account_settings.create!(account: loan, ownership_ratio: BigDecimal("0.5"), currently_due_amount: 500)
    result = assess(profile)

    assert_equal BigDecimal(250), result.total_deductions # 50% of 500
    assert_equal BigDecimal("743.75"), result.zakat_due # (30,000 - 250) x 2.5%
  end

  test "F-APP-05: the per-gram price is not rounded before the Nisab comparison" do
    per_gram = BigDecimal("100.00000047058823529411764705882353") # 85 g -> 8,500.00004
    store_daily_rates(from: "XAU", start_on: Date.new(2024, 11, 1), end_on: ANNIVERSARY, per_gram: per_gram)
    account(flat("8500.0000"))
    result = assess(profile_for("palestine"))

    assert result.nisab > BigDecimal(8_500)
    assert_equal :below_nisab, result.status
    assert_equal 0, result.zakat_due
  end

  test "F-APP-06: after the anniversary the Hawl is assessed on the anniversary, not today" do
    account([ [ START - 1, 10_000 ], [ Date.new(2026, 1, 15), 40_000 ] ])
    result = assess(profile_for("palestine"), date: Date.new(2026, 2, 19))

    assert_equal ANNIVERSARY, result.assessed_on
    assert_equal Date.new(2026, 2, 19), result.requested_on
    assert_equal BigDecimal(250), result.zakat_due # 10,000 on the anniversary, not 40,000 today
  end

  test "F-APP-07: unknown history before the start is an estimate, not a due amount" do
    account([ [ START, 10_000 ] ])
    result = assess(profile_for("hanafi"))

    assert_equal :insufficient_history, result.status
    assert_nil result.zakat_due
    assert_equal BigDecimal(250), result.estimated_zakat_due
    assert result.continuity.estimated
    assert_contract(result)
  end

  test "F-APP-08: money acquired during the Hawl counts toward Nisab though it has its own Hawl" do
    account([ [ START - 1, 9_000 ], [ Date.new(2025, 8, 1), 6_000 ] ])
    profile = profile_for("hanbali")
    profile.manual_assets.create!(name: "Gift", kind: "cash", amount: 4_000, currency: "USD", acquired_on: Date.new(2025, 6, 1))
    result = assess(profile)

    # 6,000 matured + 4,000 young = 10,000 >= 8,500; only the matured 6,000 is charged.
    assert result.above_nisab
    assert_equal :due, result.status
    assert_equal BigDecimal(150), result.zakat_due
  end

  test "F-APP-08: the whole cash balance counts toward Nisab, not only its separate-Hawl floor" do
    # Money moves from one account to another on 1 Aug: the total stays 10,000
    # all year, but each account's lowest balance (4,000 + 1,000) is below Nisab.
    account([ [ START - 1, 9_000 ], [ Date.new(2025, 8, 1), 4_000 ] ], name: "Checking")
    account([ [ START - 1, 1_000 ], [ Date.new(2025, 8, 1), 6_000 ] ], name: "Savings")
    result = assess(profile_for("hanbali"))

    # 10,000 >= 8,500 toward Nisab; the matured 5,000 is charged: 125.
    assert result.above_nisab
    assert_equal :due, result.status
    assert_equal BigDecimal(125), result.zakat_due
  end

  test "H-03: past days with no stored price are unknown, even when the provider would answer" do
    ExchangeRate.where(from_currency: "XAU", date: ...Date.new(2025, 6, 1)).delete_all
    account(flat(10_000))
    profile = profile_for("hanafi")
    provider = ->(from:, to:, date:, **) { from == "XAU" ? OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: date) : nil }
    ExchangeRate.unstub(:find_or_fetch_rate) # the setup stub would shadow this one

    ExchangeRate.stub(:find_or_fetch_rate, provider) do
      assert_equal BigDecimal(100), profile.metal_prices(date: Date.new(2025, 2, 1)).gold.per_gram, "the provider answers for past days"
      result = assess(profile)
      # Jan-May has no stored gold price: the Hawl is an estimate, not due.
      assert_equal :insufficient_history, result.status
      assert_nil result.zakat_due
    end
  end

  test "F-APP-09: the lowest balance is the upper end; FIFO gives the lower end" do
    account([ [ START - 1, 10_000 ], [ Date.new(2025, 4, 1), 15_000 ], [ Date.new(2025, 7, 1), 9_000 ] ])
    %w[maliki shafii hanbali].each do |school|
      result = assess(profile_for(school))
      assert_equal :requires_review, result.status, school
      assert_nil result.zakat_due, school
      assert_equal [ BigDecimal(100), BigDecimal(225) ], [ result.lower_bound, result.upper_bound ], school # 4,000 / 9,000 matured
      assert_includes result.blockers, :spending_order_unknown
      Zakat::Profile.where(user: @user).destroy_all
    end
  end

  test "F-APP-10: the scan continues past the first anniversary" do
    account([ [ Date.new(2023, 12, 31), 10_000 ], [ Date.new(2025, 1, 10), 20_000 ], [ Date.new(2025, 6, 1), 5_000 ], [ Date.new(2025, 6, 11), 20_000 ] ])
    start = Date.new(2024, 1, 1)
    second = Date.new(2025, 12, 10) # second Hijri anniversary of 2024-01-01
    profile = profile_for("palestine", hawl_start: start)
    result = assess(profile, date: second, hawl_start: start)
    scan = Zakat::HawlTracker.new(profile, today: second).continuity

    first_year = scan.completed.first
    assert_equal [ start, false ], [ first_year.first, first_year.last ]
    assert_equal Date.new(2025, 6, 1), scan.broken_on, "the second year's dip is seen"
    assert_equal Date.new(2025, 6, 11), scan.effective_start_on
    assert_equal first_year[1], result.assessed_on, "assessed on the first anniversary, the latest completed"
    assert_equal BigDecimal(250), result.zakat_due # 10,000 on that anniversary
  end

  test "F-APP-11/F-APP-12: every status keeps the amount contract; missing information has no number" do
    account(flat(30_000))
    profile = profile_for("palestine")
    profile.manual_assets.create!(name: "Mortgage", kind: "long_term_debt", amount: 100_000, currency: "USD")
    result = assess(profile)

    assert_equal :missing_information, result.status
    assert_nil result.zakat_due
    assert_contract(result)
  end

  test "F-APP-13: account currencies are valued from stored rates (through USD), like the Hawl scan" do
    # Only USD/ILS and USD/JOD are stored (as an import of central-bank rates
    # gives them); there is no provider. 3,600 ILS = 1,000 USD = 709 JOD.
    store_daily_rates(from: "USD", to: "ILS", start_on: Date.new(2025, 6, 1), end_on: Date.new(2025, 6, 30), rate: "3.6")
    store_daily_rates(from: "USD", to: "JOD", start_on: Date.new(2025, 6, 1), end_on: Date.new(2025, 6, 30), rate: "0.709")
    profile = Zakat::Profile.create!(user: @user, family: @family, currency: "JOD", methodology: "hanafi", nisab_basis: "gold")
    wallet = @family.accounts.create!(name: "Wallet", balance: 3_600, currency: "ILS", owner: @user, accountable: Depository.new(subtype: "checking"))
    wallet.balances.create!(date: Date.new(2025, 6, 1), balance: 3_600, currency: "ILS", start_cash_balance: 3_600)

    item = Zakat::AssetCollector.new(profile.reload, date: Date.new(2025, 6, 30)).items.find { |i| i.account_id == wallet.id }
    assert_equal BigDecimal("709"), item.value.round(2) # 1/3.6 is not exact; the error is ~1e-30
  end

  test "F-APP-07 (UI): an ended Hawl with unknown history is shown as not verified, not as due" do
    account([ [ START, 10_000 ] ]) # no balance before the start: the start is presumed
    unknown = Zakat::HawlTracker.new(profile_for("hanafi"), today: ANNIVERSARY + 1)
    assert_equal :due, unknown.status
    assert_equal :due_unverified, unknown.display_status

    Zakat::Profile.where(user: @user).destroy_all
    @family.accounts.destroy_all
    account(flat(10_000))
    known = Zakat::HawlTracker.new(profile_for("hanafi"), today: ANNIVERSARY + 1)
    assert_equal :due, known.display_status
  end

  # --- H findings (historical data) ----------------------------------------------

  test "H-01: a manual price never applies before the day it was entered, nor long after" do
    ExchangeRate.where(from_currency: %w[XAU XAG]).delete_all
    entered = Date.new(2025, 6, 1)
    prices = ->(date) { Zakat::MetalPrices.new(currency: "USD", date: date, manual: { gold: 100, silver: 1 }, manual_on: entered) }

    assert prices.call(entered - 1).gold.missing?
    assert prices.call(entered).gold.manual?
    assert prices.call(entered + Zakat::MetalPrices.manual_max_age_days).gold.manual?
    assert prices.call(entered + Zakat::MetalPrices.manual_max_age_days + 1).gold.missing?
  end

  test "H-02: a live observation older than the staleness limit is reported stale, not used" do
    ExchangeRate.where(from_currency: %w[XAU XAG]).delete_all
    date = Date.new(2025, 6, 30)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: date - 30))
    gold = Zakat::MetalPrices.new(currency: "USD", date: date).gold

    assert gold.stale?
    assert gold.missing?
    assert_equal date - 30, gold.date
  end

  test "H-02: an observation dated after the requested day is never used" do
    ExchangeRate.where(from_currency: %w[XAU XAG]).delete_all
    date = Date.new(2025, 6, 30)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: date + 1))
    assert Zakat::MetalPrices.new(currency: "USD", date: date).gold.missing?
  end

  test "H-02: stored rates are read as of the day, within the age limit" do
    history = Zakat::RateHistory.new(from: "XAU", to: "USD", through: Date.new(2026, 12, 31), max_age_days: 7)
    ExchangeRate.where(from_currency: "XAU", date: Date.new(2025, 6, 2)..Date.new(2025, 6, 30)).delete_all

    assert_equal Date.new(2025, 6, 1), history.on(Date.new(2025, 6, 8)).observed_on
    assert_nil history.on(Date.new(2025, 6, 9)), "9 days old is beyond the limit"
    assert_equal Date.new(2025, 7, 1), history.on(Date.new(2025, 7, 1)).observed_on
  end
end
