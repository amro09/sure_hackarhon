require "test_helper"
require "pdf-reader"

class Zakat::CalculationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: Date.current))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: Date.current))
  end

  def build_record(end_on:, start_on:, due:, assets:, hijri:, currency: "USD")
    @profile.calculations.create!(
      hawl_start_on: start_on, hawl_end_on: end_on, hijri_label: hijri, methodology: "hanafi", rules: Zakat::Rulebook.current.resolve("hanafi"),
      rulebook_version: 1, nisab_basis: "gold", gold_price_per_gram: 100, silver_price_per_gram: 1, price_source: "live", prices_on: end_on,
      nisab_amount: 8500, total_assets: assets, total_deductions: 0, net_wealth: assets, rate: 0.025, zakat_due: due, currency: currency,
      breakdown: [ { item_key: "manual:1", source: "manual", name: "Savings", category: "cash", side: "asset", value: assets.to_s, zakatable: assets.to_s,
                     included: true, rule: "acquired_during_hawl", reason: "cash", reason_params: {}, pool: "money", approximation: false } ],
      steps: [ { key: "prices", prices: { gold: { per_gram: 100, source: "live", provider: "test", pair: "XAU/USD", date: end_on.iso8601 } } },
               { key: "total_assets", amount: assets }, { key: "rate", rate: 0.025 }, { key: "due", amount: due } ]
    )
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get zakat_calculations_url

    assert_redirected_to root_path
  end

  test "the calculation page explains why a record cannot be saved yet" do
    travel_to Date.new(2026, 12, 4) do
      sign_in @admin
      get zakat_calculator_url
    end

    assert_match I18n.t("zakat.calculations.blockers.hawl_not_complete", hijri: "1 Ramadan 1448 AH", date: "DATE").split("DATE").first, response.body
    assert_select "button", text: I18n.t("zakat.calculations.save.button"), count: 0
  end

  test "saving before the Hawl ends is refused" do
    sign_in @admin

    assert_no_difference -> { Zakat::Calculation.count } do
      post zakat_calculations_url
    end
    assert_redirected_to zakat_calculator_path
  end

  test "the annual report shows the breakdown, steps, prices, payments and the previous year" do
    previous = build_record(start_on: Date.new(2025, 3, 1), end_on: Date.new(2026, 2, 18), due: 400, assets: 16_000, hijri: "1 Ramadan 1447 AH")
    calculation = build_record(start_on: Date.new(2026, 2, 18), end_on: Date.new(2027, 2, 8), due: 500, assets: 20_000, hijri: "1 Ramadan 1448 AH")
    @profile.payments.create!(calculation: calculation, amount: 200, currency: "USD", paid_on: Date.new(2027, 2, 9), beneficiary: "Food bank", beneficiary_category: "poor")
    sign_in @admin

    get zakat_calculation_url(calculation)

    assert_response :success
    assert_match "Savings", response.body
    assert_match I18n.t("zakat.reasons.cash"), response.body
    assert_match "Food bank", response.body
    assert_match previous.hijri_label, response.body
    assert_match I18n.t("zakat.calculations.report.comparison"), response.body
    assert_match I18n.t("zakat.shared.disclaimer").squish.first(40), response.body.squish
    assert_match "https://islamqa.info/ar/answers/59866", response.body
    assert_select ".privacy-sensitive", minimum: 8
  end

  test "print view uses the print layout" do
    calculation = build_record(start_on: Date.new(2026, 2, 18), end_on: Date.new(2027, 2, 8), due: 500, assets: 20_000, hijri: "1 Ramadan 1448 AH")
    sign_in @admin

    get print_zakat_calculation_url(calculation)

    assert_response :success
    assert_select "body.print-body"
    assert_match I18n.t("zakat.shared.disclaimer").squish.first(40), response.body.squish
  end

  test "the PDF download is a readable report" do
    calculation = build_record(start_on: Date.new(2026, 2, 18), end_on: Date.new(2027, 2, 8), due: 500, assets: 20_000, hijri: "1 Ramadan 1448 AH")
    @profile.payments.create!(calculation: calculation, amount: 200, currency: "USD", paid_on: Date.new(2027, 2, 9), beneficiary: "مسجد")
    sign_in @admin

    get zakat_calculation_url(calculation, format: :pdf)

    assert_response :success
    assert_equal "application/pdf", response.media_type
    assert_match "attachment", response.headers["Content-Disposition"]
    text = PDF::Reader.new(StringIO.new(response.body)).pages.map(&:text).join("\n")
    assert_match "1 Ramadan 1448 AH", text
    assert_match "$500.00", text
    assert_match "Savings", text
    assert_match "islamqa.info", text
    assert_match "print view", text.squish
  end

  test "exports the history as CSV" do
    build_record(start_on: Date.new(2026, 2, 18), end_on: Date.new(2027, 2, 8), due: 500, assets: 20_000, hijri: "1 Ramadan 1448 AH")
    sign_in @admin

    get zakat_calculations_url(format: :csv)

    assert_response :success
    rows = CSV.parse(response.body)
    assert_equal I18n.t("zakat.calculations.csv.hawl_start_on"), rows.first.first
    assert_equal [ "2026-02-18", "2027-02-08", "1 Ramadan 1448 AH" ], rows.second.first(3)
    assert_includes rows.second, "500.0"
  end

  test "saving after the Hawl ends records it, once" do
    # The member counts 0% of the accounts shared with them, so nothing is
    # missing and their wealth is the entry below.
    profile = Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "hanafi", nisab_basis: "gold", hawl_start_on: Date.new(2026, 2, 18))
    profile.manual_assets.create!(name: "Savings", kind: "cash", amount: 20_000, currency: "USD")
    # The Hawl is confirmed day by day from stored prices (H-02/H-03).
    store_synthetic_metal_prices(start_on: Date.new(2026, 2, 1), end_on: Date.new(2027, 2, 28))

    travel_to Date.new(2027, 2, 9) do
      sign_in @member
      get zakat_calculator_url
      assert_select "button", text: I18n.t("zakat.calculations.save.button")

      assert_difference -> { profile.calculations.count }, 1 do
        post zakat_calculations_url
      end
      calculation = profile.calculations.sole
      assert_redirected_to zakat_calculation_path(calculation)
      assert_equal BigDecimal(500), calculation.zakat_due

      assert_no_difference -> { profile.calculations.count } do
        post zakat_calculations_url
      end

      get zakat_calculations_url
      assert_match calculation.hijri_label, response.body
    end
  end

  test "deletes a record and keeps its payments" do
    calculation = build_record(start_on: Date.new(2026, 2, 18), end_on: Date.new(2027, 2, 8), due: 500, assets: 20_000, hijri: "1 Ramadan 1448 AH")
    payment = @profile.payments.create!(calculation: calculation, amount: 200, currency: "USD", paid_on: Date.new(2027, 2, 9))
    sign_in @admin

    delete zakat_calculation_url(calculation)

    assert_redirected_to zakat_calculations_path
    assert_nil payment.reload.calculation
  end

  test "another member cannot open, print, download or delete your records" do
    calculation = build_record(start_on: Date.new(2026, 2, 18), end_on: Date.new(2027, 2, 8), due: 500, assets: 20_000, hijri: "1 Ramadan 1448 AH")
    Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "shafii", nisab_basis: "silver")
    sign_in @member

    get zakat_calculation_url(calculation)
    assert_response :not_found
    get print_zakat_calculation_url(calculation)
    assert_response :not_found
    get zakat_calculation_url(calculation, format: :pdf)
    assert_response :not_found
    delete zakat_calculation_url(calculation)
    assert_response :not_found

    get zakat_calculations_url(format: :csv)
    assert_equal 1, CSV.parse(response.body).size
  end
end
