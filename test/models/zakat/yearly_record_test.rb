require "test_helper"

class Zakat::YearlyRecordTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_member)
    @profile = Zakat::Profile.create!(user: @user, family: @user.family, currency: "USD", methodology: "hanafi", nisab_basis: "gold", hawl_start_on: Date.new(2026, 2, 18))
    @profile.manual_assets.create!(name: "Savings", kind: "cash", amount: 20_000, currency: "USD")
    @due = Date.new(2027, 2, 8)
    # The Hawl scan reads each day's Nisab from stored prices (H-02/H-03:
    # never today's price for a past day), so the year has a price history.
    store_synthetic_metal_prices(start_on: Date.new(2026, 2, 1), end_on: @due + 30)
    stub_prices(gold: 100, silver: 1)
  end

  def stub_prices(gold:, silver:)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: gold * Zakat::TROY_OUNCE_GRAMS, date: @due)) if gold
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: silver * Zakat::TROY_OUNCE_GRAMS, date: @due)) if silver
  end

  test "cannot be saved before the Hawl ends" do
    record = Zakat::YearlyRecord.new(@profile, today: @due - 1)

    assert_equal [ :hawl_not_complete ], record.blockers
    assert_raises(ArgumentError) { record.save! }
  end

  test "cannot be saved without a Hawl, a price or blocking information" do
    @profile.update!(hawl_start_on: nil)
    assert_includes Zakat::YearlyRecord.new(@profile, today: @due).blockers, :hawl_not_started

    @profile.update!(hawl_start_on: Date.new(2026, 2, 18))
    stub_prices(gold: 100, silver: nil)
    silver_rows = ExchangeRate.where(from_currency: "XAG").delete_all
    assert_operator silver_rows, :>, 0
    assert_includes Zakat::YearlyRecord.new(@profile, today: @due).blockers, :prices_missing

    store_synthetic_metal_prices(start_on: Date.new(2026, 2, 1), end_on: @due + 30)
    stub_prices(gold: 100, silver: 1)
    @profile.manual_assets.create!(name: "Loan to a friend", kind: "receivable", amount: 500, currency: "USD")
    assert_equal [ :missing_information ], Zakat::YearlyRecord.new(@profile, today: @due).blockers
  end

  test "an estimated Hawl (no price history) cannot be saved as a final record" do
    ExchangeRate.where(from_currency: %w[XAU XAG]).delete_all
    record = Zakat::YearlyRecord.new(@profile, today: @due)

    assert_equal :insufficient_history, record.dashboard.result.status
    assert_nil record.dashboard.result.zakat_due
    assert_equal [ :result_not_definitive ], record.blockers
    assert_raises(ArgumentError) { record.save! }
  end

  test "saves a frozen record of the Hawl and starts the next one" do
    calculation = Zakat::YearlyRecord.new(@profile, today: @due).save!

    assert_equal Date.new(2026, 2, 18), calculation.hawl_start_on
    assert_equal @due, calculation.hawl_end_on
    assert_equal "1 Ramadan 1448 AH", calculation.hijri_label
    assert_equal BigDecimal(500), calculation.zakat_due
    assert_equal BigDecimal(8500), calculation.nisab_amount
    assert_equal "live", calculation.price_source
    assert calculation.asset_lines.any? { |line| line.name == "Savings" && line.included }
    assert_equal BigDecimal(100), BigDecimal(calculation.saved_prices.dig("gold", "per_gram").to_s)
    assert_equal %w[total_assets deductions net nisab rate due], calculation.calculation_steps.map { |step| step["key"] }
    assert_equal Zakat::Rulebook.current.resolve("hanafi"), calculation.rules

    hawl = @profile.reload.hawl_tracker(today: @due + 1)
    assert_equal @due, hawl.start_on
    assert_equal :in_progress, hawl.status
  end

  test "later changes never alter a saved record" do
    calculation = Zakat::YearlyRecord.new(@profile, today: @due).save!
    @profile.manual_assets.sole.update!(amount: 1)
    @profile.update!(methodology: "shafii")

    calculation.reload
    assert_equal BigDecimal(500), calculation.zakat_due
    assert_equal "hanafi", calculation.methodology
    assert_equal BigDecimal(20_000), calculation.asset_lines.find { |line| line.name == "Savings" }.value
  end

  test "payments made during the Hawl are linked only when the member chose to count them" do
    payment = @profile.payments.create!(amount: 100, currency: "USD", paid_on: Date.new(2026, 12, 1))

    calculation = Zakat::YearlyRecord.new(@profile, today: @due).save!
    assert_nil payment.reload.calculation

    calculation.destroy!
    @profile.update!(scholar_choices: { "advance_payments" => "count_toward_hawl" })
    calculation = Zakat::YearlyRecord.new(@profile, today: @due).save!
    assert_equal calculation, payment.reload.calculation
    assert_equal BigDecimal(400), calculation.remaining_money.amount
  end
end
