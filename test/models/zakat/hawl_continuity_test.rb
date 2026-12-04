require "test_helper"

# The nisab_continuity rule (rulebook v2) applied day by day over the Hawl,
# and the Calculator's status. Synthetic prices from the research addendum:
# gold 100 USD per fine gram, so the gold Nisab (85 g) is 8,500.
class Zakat::HawlContinuityTest < ActiveSupport::TestCase
  OUNCE = BigDecimal("31.1034768")

  setup do
    @user = users(:empty)
    @family = families(:empty)
    @start = Date.new(2026, 2, 18)
    @end = Zakat::HijriDate.from_date(@start).next_year.to_date
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU", to: "USD")).returns(OpenStruct.new(rate: 100 * OUNCE, date: @end))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG", to: "USD")).returns(OpenStruct.new(rate: 1 * OUNCE, date: @end))
    # Dated daily observations: the scan reads each day's Nisab from them.
    store_synthetic_metal_prices(start_on: @start - 30, end_on: @end)
  end

  def profile_for(methodology)
    Zakat::Profile.create!(user: @user, family: @family, currency: "USD", methodology: methodology, nisab_basis: "gold", hawl_start_on: @start)
  end

  def cash_account(amount)
    @family.accounts.create!(name: "Checking", balance: amount, currency: "USD", owner: @user, accountable: Depository.new(subtype: "checking"))
  end

  def balance(account, date, amount)
    account.balances.create!(date: date, balance: amount, currency: "USD", start_cash_balance: amount)
  end

  # Cash 10,000 all year, except 8,000 for ten days mid-year (addendum point 9).
  def dipping_account
    cash_account(10_000).tap do |account|
      balance(account, @start - 1, 10_000)
      balance(account, Date.new(2026, 6, 1), 8_000)
      balance(account, Date.new(2026, 6, 11), 10_000)
    end
  end

  def calculate(profile)
    Zakat::Calculator.new(profile, date: @end, hawl_start: @start).result
  end

  test "continuous: a dip below Nisab breaks the Hawl and it restarts on the next day at or above Nisab" do
    dipping_account
    continuity = Zakat::HawlTracker.new(profile_for("shafii"), today: @end).continuity

    assert_equal "continuous", continuity.rule
    assert_equal Date.new(2026, 6, 1), continuity.broken_on
    assert_equal Date.new(2026, 6, 11), continuity.effective_start_on
    assert continuity.completes_on > @end
    assert_not continuity.approximation, "every day has a dated observation"
    assert_not continuity.estimated
  end

  test "start and end (Hanafi): a dip that is not a total loss does not break the Hawl" do
    dipping_account
    continuity = Zakat::HawlTracker.new(profile_for("hanafi"), today: @end).continuity

    assert_equal "start_and_end", continuity.rule
    assert_not continuity.broken?
    # F-APP-10: the scan continues past the anniversary, so the Hawl that ran
    # from @start completed on @end (verified) and the next one starts there.
    assert_equal [ @start, @end, false ], continuity.completed.last
    assert_equal @end, continuity.effective_start_on
  end

  test "start and end (Hanafi): a total of zero ends the Hawl" do
    account = cash_account(10_000)
    balance(account, @start - 1, 10_000)
    balance(account, Date.new(2026, 6, 1), 0)
    balance(account, Date.new(2026, 7, 1), 9_000)

    continuity = Zakat::HawlTracker.new(profile_for("hanafi"), today: @end).continuity
    assert_equal Date.new(2026, 6, 1), continuity.broken_on
    assert_equal Date.new(2026, 7, 1), continuity.effective_start_on
  end

  test "days before an account's first balance are unknown, not zero, and the start is estimated" do
    account = cash_account(10_000)
    balance(account, Date.new(2026, 5, 1), 10_000)

    continuity = Zakat::HawlTracker.new(profile_for("maliki"), today: @end).continuity
    assert_not continuity.broken?, "unknown days never break the Hawl"
    assert_equal Date.new(2026, 5, 1), continuity.known_from
    assert continuity.estimated
  end

  test "the daily Nisab follows stored metal rates, each day its own observation" do
    account = cash_account(10_000)
    balance(account, @start - 1, 10_000)
    store_daily_rates(from: "XAU", start_on: Date.new(2026, 9, 1), end_on: @end, per_gram: 130)

    # From 1 September the Nisab is 85 x 130 = 11,050, above the 10,000 held.
    continuity = Zakat::HawlTracker.new(profile_for("hanbali"), today: @end).continuity
    assert_equal Date.new(2026, 9, 1), continuity.broken_on
    assert_nil continuity.effective_start_on
    assert_not continuity.approximation
  end

  test "H-02: an observation older than the staleness limit is not carried forward" do
    account = cash_account(10_000)
    balance(account, @start - 1, 10_000)
    ExchangeRate.where(from_currency: "XAU").where(date: Date.new(2026, 6, 1)..Date.new(2026, 6, 30)).delete_all

    continuity = Zakat::HawlTracker.new(profile_for("hanbali"), today: @end).continuity
    gap = (Date.new(2026, 6, 1)..Date.new(2026, 6, 30)).count - Zakat::RateHistory.max_age_days
    assert_equal gap, continuity.unknown_days, "days past the limit have no Nisab"
    assert continuity.approximation
    assert_not continuity.broken?, "unknown days neither break nor confirm the Hawl"
  end

  test "H-03: with no dated observation at all, no past day is priced at today's rate" do
    ExchangeRate.where(from_currency: %w[XAU XAG]).delete_all
    account = cash_account(10_000)
    balance(account, @start - 1, 10_000)
    profile = profile_for("palestine")

    continuity = Zakat::HawlTracker.new(profile, today: @end).continuity
    assert_equal 1, continuity.known_days, "only the assessment day itself has a price"
    assert continuity.approximation

    result = calculate(profile)
    assert_equal :insufficient_history, result.status, "the anniversary cannot be verified without daily prices"
    assert_nil result.zakat_due
    assert_equal BigDecimal(250), result.estimated_zakat_due
    assert_includes result.blockers, :price_or_rate_gaps
  end

  test "addendum: cash dipping to 8,000 for ten days; only the Hanafi Hawl completes" do
    dipping_account

    hanafi = calculate(profile_for("hanafi"))
    assert_equal :due, hanafi.status
    assert_equal BigDecimal(250), hanafi.zakat_due

    %w[palestine shafii maliki hanbali].each do |school|
      Zakat::Profile.where(user: @user).destroy_all
      result = calculate(profile_for(school))

      assert_equal :hawl_not_completed, result.status, school
      assert_nil result.zakat_due, "#{school}: no amount is owed while the Hawl is not complete (F-APP-11)"
      assert_equal BigDecimal(250), result.projected_zakat_due, "#{school}: the amount is kept as a projection"
    end
  end

  test "status precedence: below Nisab before the Hawl" do
    account = cash_account(5_000)
    balance(account, @start - 1, 5_000)

    result = calculate(profile_for("shafii"))
    assert_equal :below_nisab, result.status
    assert_nil result.projected_zakat_due
  end

  test "the Hawl page shows the break and the new start" do
    dipping_account
    profile = profile_for("palestine")

    assert Zakat::HawlTracker.new(profile, today: @end).continuity.broken?
    ApplicationController.renderer.render(partial: "zakat/shared/continuity",
                                          locals: { continuity: Zakat::HawlTracker.new(profile, today: @end).continuity }).then do |html|
      assert_includes html, I18n.t("zakat.continuity.broken_title")
    end
  end
end
