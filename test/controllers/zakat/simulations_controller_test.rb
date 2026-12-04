require "test_helper"

class Zakat::SimulationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @admin.update!(preferences: (@admin.preferences || {}).merge("preview_features_enabled" => true))
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: Date.current))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: Date.current))
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get zakat_simulation_url

    assert_redirected_to root_path
  end

  test "shows the four schools and the simulation form" do
    sign_in @admin

    get zakat_simulation_url

    assert_response :success
    %w[hanafi maliki shafii hanbali].each { |school| assert_match ERB::Util.html_escape(I18n.t("zakat.methodologies.#{school}")), response.body }
    assert_select "form[method=get][action='#{zakat_simulation_path}']"
    assert_select "input[name='simulation[prices][gold]']"
    assert_select "input[name='simulation[item_values][account:#{accounts(:depository).id}]']"
    assert_match I18n.t("zakat.simulations.show.nothing_saved"), response.body
  end

  test "runs a simulation from the query string without saving anything" do
    sign_in @admin

    assert_no_difference %w[Zakat::ManualAsset.count Zakat::Calculation.count Zakat::Payment.count Zakat::AccountSetting.count] do
      get zakat_simulation_url, params: { simulation: {
        prices: { gold: "200" },
        extras: { "0" => { name: "Inheritance", kind: "cash", amount: "50000" } }
      } }
    end

    assert_response :success
    assert_match I18n.t("zakat.simulations.show.results_title"), response.body
    assert_select "input[name='simulation[extras][0][name]'][value='Inheritance']"
    assert_select "input[name='simulation[prices][gold]'][value='200.0']"
  end

  test "invalid values are reported, not saved" do
    sign_in @admin

    get zakat_simulation_url, params: { simulation: { prices: { gold: "-3" } } }

    assert_response :success
    assert_match I18n.t("zakat.simulations.show.errors.price"), response.body
  end
end
