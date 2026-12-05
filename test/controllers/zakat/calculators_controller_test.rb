require "test_helper"

class Zakat::CalculatorsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @admin.update!(preferences: (@admin.preferences || {}).merge("preview_features_enabled" => true))
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: BigDecimal("3110.34768"), date: Date.current))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: BigDecimal("31.1034768"), date: Date.current))
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get zakat_calculator_url

    assert_redirected_to root_path
  end

  test "shows the steps, every line with its reason, and the rulebook references" do
    zakat_profiles(:admin).manual_assets.create!(name: "Wedding set", kind: "gold", weight_grams: 30, purity: 0.875, usage: "personal_jewelry", currency: "USD")
    sign_in @admin

    get zakat_calculator_url

    assert_response :success
    assert_match "Wedding set", response.body
    assert_match I18n.t("zakat.reasons.jewelry_zakatable"), response.body
    assert_match I18n.t("zakat.calculators.steps.title"), response.body
    assert_match "https://islamqa.info/ar/answers/59866", response.body
    assert_match I18n.t("zakat.shared.disclaimer").squish.first(40), response.body.squish
    assert_select ".privacy-sensitive", minimum: 4
  end

  test "a reference without a url is shown as text, not as a link" do
    sign_in @admin

    get zakat_calculator_url

    assert_response :success
    title = Zakat::Rulebook.current.all_references.find { |ref| ref.key == "ps_scholar_answers" }.title
    assert_select "span", text: title
    assert_select "a", text: title, count: 0
    assert_select "a[href^='docs/']", count: 0
  end

  test "the dashboard shows the estimate" do
    sign_in @admin

    get zakat_url

    assert_response :success
    assert_match I18n.t("zakat.dashboard.overview.figures.due"), response.body
  end
end
