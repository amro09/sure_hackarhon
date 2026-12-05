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
    assert continuity.approximation, "no stored XAU rate: today's price stands in for the daily Nisab"
    assert_not continuity.estimated
  end

  test "start and end (Hanafi): a dip that is not a total loss does not break the Hawl" do
    dipping_account
    continuity = Zakat::HawlTracker.new(profile_for("hanafi"), today: @end).continuity

    assert_equal "start_and_end", continuity.rule
    assert_not continuity.broken?
    assert_equal @start, continuity.effective_start_on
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

  test "the daily Nisab follows stored metal rates, carried forward" do
    account = cash_account(10_000)
    balance(account, @start - 1, 10_000)
    ExchangeRate.create!(from_currency: "XAU", to_currency: "USD", date: @start - 10, rate: 100 * OUNCE)
    ExchangeRate.create!(from_currency: "XAU", to_currency: "USD", date: Date.new(2026, 9, 1), rate: 130 * OUNCE)

    # From 1 September the Nisab is 85 x 130 = 11,050, above the 10,000 held.
    continuity = Zakat::HawlTracker.new(profile_for("hanbali"), today: @end).continuity
    assert_equal Date.new(2026, 9, 1), continuity.broken_on
    assert_nil continuity.effective_start_on
    assert_not continuity.approximation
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
      assert_equal 0, result.zakat_due, school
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

  test "a broken Hawl counts its days from the new effective start" do
    dipping_account
    profile = profile_for("shafii")

    travel_to Date.new(2026, 12, 4) do
      hawl = Zakat::HawlTracker.new(profile)
      continuity = hawl.continuity
      assert continuity.broken?

      current = hawl.effective(continuity)
      assert_equal Date.new(2026, 6, 11), current.start_on
      assert_equal continuity.completes_on, current.end_on
      assert_equal (Date.new(2026, 12, 4) - Date.new(2026, 6, 11)).to_i, current.days_elapsed
      assert_equal current.days_total, current.days_elapsed + current.days_left
      assert_equal 289, hawl.days_elapsed, "the member's own Hawl is unchanged"

      html = ApplicationController.renderer.render(partial: "zakat/shared/hawl_counter", locals: { hawl: hawl, continuity: continuity })
      assert_includes html, I18n.t("zakat.shared.hawl_counter.day_of", day: current.days_elapsed + 1, total: current.days_total)
      assert_includes html, Zakat::HijriDate.from_date(Date.new(2026, 6, 11)).to_s
      assert_includes html, I18n.t("zakat.shared.hawl_counter.estimated"), "today's price stood in for the daily Nisab"
    end
  end

  test "while wealth is still below Nisab no Hawl is counted, never day 0" do
    account = cash_account(10_000)
    balance(account, @start - 1, 10_000)
    balance(account, Date.new(2026, 6, 1), 8_000)
    profile = profile_for("shafii")

    travel_to Date.new(2026, 12, 4) do
      hawl = Zakat::HawlTracker.new(profile)
      continuity = hawl.continuity
      assert_not continuity.running?
      assert_nil hawl.effective(continuity)

      html = ApplicationController.renderer.render(partial: "zakat/shared/hawl_counter", locals: { hawl: hawl, continuity: continuity })
      assert_includes html, I18n.t("zakat.shared.hawl_counter.paused")
      assert_not_includes html, "Day 0"
    end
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
