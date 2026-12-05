require "application_system_test_case"

# The settings form's zakat-settings Stimulus controller: the rules a
# methodology leaves to the member follow the methodology select, a hidden
# rule's field is disabled (it submits nothing), and choosing Custom or a
# missing price's link opens the advanced section.
class ZakatSettingsTest < ApplicationSystemTestCase
  setup do
    ensure_tailwind_build
    @admin = users(:family_admin)
    @admin.update!(preferences: (@admin.preferences || {}).merge("preview_features_enabled" => true))
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    sign_in @admin
  end

  def stub_live_prices
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: Date.current))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: Date.current))
  end

  def restricted_funds_field
    find("select[name='zakat_profile[rule_overrides][restricted_funds]']", visible: :all)
  end

  test "the rules left to the member follow the methodology, and Custom opens the advanced settings" do
    stub_live_prices
    visit edit_zakat_profile_path

    assert_selector "label", text: I18n.t("zakat.rules.restricted_funds.title"), visible: true
    assert_not restricted_funds_field.disabled?
    assert_no_selector "details#zakat-advanced-settings[open]"

    select I18n.t("zakat.methodologies.palestine"), from: I18n.t("zakat.profiles.form.methodology")
    assert_no_selector "label", text: I18n.t("zakat.rules.restricted_funds.title"), visible: true
    assert restricted_funds_field.disabled?

    select I18n.t("zakat.methodologies.hanbali"), from: I18n.t("zakat.profiles.form.methodology")
    assert_selector "label", text: I18n.t("zakat.rules.restricted_funds.title"), visible: true
    assert_not restricted_funds_field.disabled?

    select I18n.t("zakat.methodologies.custom"), from: I18n.t("zakat.profiles.form.methodology")
    assert_selector "details#zakat-advanced-settings[open]"
    assert_selector "label", text: I18n.t("zakat.profiles.form.custom_base"), visible: true
  end

  test "a missing price's link opens the advanced settings at the price field" do
    visit edit_zakat_profile_path
    find("details#zakat-advanced-settings").evaluate_script("this.open = false")
    assert_no_selector "details#zakat-advanced-settings[open]"

    click_link I18n.t("zakat.profiles.form.enter_price"), match: :first

    assert_selector "details#zakat-advanced-settings[open]"
    assert_equal "zakat_profile_manual_gold_price_per_gram", evaluate_script("document.activeElement.id")
  end
end
