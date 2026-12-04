require "test_helper"

# Live Nisab and market valuation: the price source and date are shown, the
# member's own price is the fallback, and the currency is theirs.
class Zakat::PricesTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @admin.update!(preferences: (@admin.preferences || {}).merge("preview_features_enabled" => true))
    @profile = zakat_profiles(:admin)
    sign_in @admin
  end

  test "shows the live price with its provider, pair and date" do
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU", to: "USD"))
                .returns(OpenStruct.new(rate: BigDecimal("3110.34768"), date: Date.new(2026, 12, 3)))

    get zakat_url

    assert_response :success
    assert_match "XAU/USD", response.body
    assert_match ExchangeRate.provider_name.titleize, response.body
    assert_match "$8,500.00", response.body # 85 g at 100 USD/g
  end

  test "falls back to the member's own price when there is no live rate" do
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)

    patch zakat_profile_url, params: { zakat_profile: { manual_gold_price_per_gram: "120", manual_silver_price_per_gram: "1.5", manual_prices_on: "2026-12-01" } }
    assert_redirected_to zakat_path

    get zakat_url
    assert_includes response.body, I18n.t("zakat.shared.price_source.manual", date: "").strip
    assert_match "$10,200.00", response.body # 85 g at 120 USD/g
    assert_no_match I18n.t("zakat.dashboard.overview.prices_missing_title"), response.body
  end

  test "a live price wins over the member's own price" do
    @profile.update!(manual_gold_price_per_gram: 120, manual_prices_on: Date.new(2026, 12, 1))
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU", to: "USD"))
                .returns(OpenStruct.new(rate: BigDecimal("3110.34768"), date: Date.new(2026, 12, 3)))

    assert @profile.metal_prices.gold.live?
  end

  test "a manual price needs a date" do
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)

    patch zakat_profile_url, params: { zakat_profile: { manual_gold_price_per_gram: "120", manual_prices_on: "" } }

    assert_response :unprocessable_entity
  end

  test "figures are in the member's currency, and old manual prices go when it changes" do
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "USD", to: "EUR")).returns(OpenStruct.new(rate: BigDecimal("0.9"), date: Date.current))
    @profile.update!(manual_gold_price_per_gram: 120, manual_silver_price_per_gram: 2, manual_prices_on: Date.current)

    patch zakat_profile_url, params: { zakat_profile: { currency: "EUR" } }

    @profile.reload
    assert_equal "EUR", @profile.currency
    assert_nil @profile.manual_gold_price_per_gram

    patch zakat_profile_url, params: { zakat_profile: { manual_gold_price_per_gram: "110", manual_silver_price_per_gram: "1.4", manual_prices_on: Date.current.to_s } }
    result = Zakat::Calculator.new(@profile.reload).result
    assert_equal "EUR", result.currency
    assert_equal BigDecimal(9_350), result.nisab # 85 g at 110 EUR/g
    checking = result.lines.find { |line| line.name == accounts(:depository).name }
    assert_equal BigDecimal(4_500), checking.zakatable # 5,000 USD at 0.9
  end
end
