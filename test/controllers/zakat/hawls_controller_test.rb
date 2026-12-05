require "test_helper"

class Zakat::HawlsControllerTest < ActionDispatch::IntegrationTest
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

    get zakat_hawl_url

    assert_redirected_to root_path
  end

  test "shows the Hawl dates in both calendars and the status" do
    travel_to Date.new(2026, 12, 4) do
      sign_in @admin
      get zakat_hawl_url
    end

    assert_response :success
    assert_match "1 Ramadan 1447 AH", response.body
    assert_match "1 Ramadan 1448 AH", response.body
    assert_match I18n.t("zakat.hawls.statuses.in_progress"), response.body
    assert_match I18n.t("zakat.hawls.show.days_left", count: 66), response.body
    assert_select "[data-controller='multi-series-chart']"
  end

  test "a member without a start date sees how to set one" do
    @profile.update!(hawl_start_on: nil)
    sign_in @admin

    get zakat_hawl_url

    assert_response :success
    assert_match I18n.t("zakat.hawls.show.not_started_title"), response.body
  end

  test "the dashboard shows the Hawl status and due date" do
    travel_to Date.new(2026, 12, 4) do
      sign_in @admin
      get zakat_url
    end

    assert_response :success
    assert_match I18n.t("zakat.dashboard.overview.due_on", hijri: "1 Ramadan 1448 AH"), response.body
  end

  test "the Hawl page counts the day of the Hawl" do
    travel_to Date.new(2026, 12, 4) do
      sign_in @admin
      get zakat_hawl_url
    end

    assert_response :success
    assert_match I18n.t("zakat.shared.hawl_counter.day_of", day: 290, total: 355), response.body
    assert_select "[role='progressbar'][aria-valuenow='81']"
    assert_match I18n.t("zakat.hawls.show.days_left", count: 66), response.body
    assert_match I18n.t("zakat.shared.hijri_note").squish.first(40), response.body.squish
  end

  test "the dashboard counter says the Hawl has not started, with a link to the settings" do
    @profile.update!(hawl_start_on: nil)
    sign_in @admin

    get zakat_url

    assert_response :success
    assert_match I18n.t("zakat.shared.hawl_counter.not_started"), response.body
    assert_select "a[href=?]", edit_zakat_profile_path, text: I18n.t("zakat.shared.hawl_counter.set_start")
    assert_no_match(/Day 0 of/, response.body)
  end

  test "a complete Hawl says since when, never a negative count" do
    travel_to Date.new(2027, 5, 1) do
      sign_in @admin
      get zakat_url
    end

    assert_response :success
    prefix = I18n.t("zakat.shared.hawl_counter.complete", date: "DATE", hijri: "HIJRI").split("DATE").first
    assert_match(/#{Regexp.escape(prefix)}[^<]*\(1 Ramadan 1448 AH\)/, response.body)
    assert_no_match(/-\d+ days left/, response.body)
  end

  test "a member without a profile is sent to set one up" do
    member = users(:family_member)
    member.update!(preferences: (member.preferences || {}).merge("preview_features_enabled" => true))
    sign_in member

    get zakat_hawl_url

    assert_redirected_to new_zakat_profile_path
  end
end
