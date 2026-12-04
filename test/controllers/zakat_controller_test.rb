require "test_helper"

class ZakatControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get zakat_url

    assert_redirected_to root_path
    assert_match(/preview/i, flash[:alert])
  end

  test "shows the set-up empty state to a member without settings" do
    sign_in @member

    get zakat_url

    assert_response :success
    assert_select "a[href=?]", new_zakat_profile_path
    assert_match I18n.t("zakat.shared.disclaimer").squish.first(40), response.body.squish
  end

  test "shows the dashboard with the Nisab marked missing when no price exists" do
    sign_in @admin

    get zakat_url

    assert_response :success
    assert_match I18n.t("zakat.dashboard.overview.prices_missing_title"), response.body
    assert_match "Hanafi", response.body
  end

  test "the nav shows the Zakat entry only with preview access" do
    sign_in @admin
    get root_url
    assert_select "a[href=?]", zakat_path

    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    get root_url
    assert_select "a[href=?]", zakat_path, count: 0
  end

  test "the dashboard shows the same reminders the emails send" do
    travel_to Date.new(2027, 2, 5) do
      sign_in @admin
      get zakat_url
    end

    assert_response :success
    assert_match I18n.t("zakat.reminders.due_soon.title"), response.body
  end
end
