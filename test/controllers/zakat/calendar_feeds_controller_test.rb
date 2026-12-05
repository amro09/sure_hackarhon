require "test_helper"

class Zakat::CalendarFeedsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @admin.update!(preferences: (@admin.preferences || {}).merge("preview_features_enabled" => true))
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "creating a link and serving the feed without a session" do
    sign_in @admin
    post zakat_calendar_feed_url
    assert_redirected_to zakat_hawl_path
    token = @profile.reload.calendar_feed_token
    assert token.present?

    reset!
    get zakat_feed_url(token: token)

    assert_response :success
    assert_equal "text/calendar", response.media_type
    assert_match "BEGIN:VCALENDAR", response.body
    assert_match "DTSTART;VALUE=DATE:20270208", response.body
    assert_match "1 Ramadan 1448 AH", response.body
    assert_match "TRIGGER:-P7D", response.body
  end

  test "the feed carries no amounts" do
    @profile.manual_assets.create!(name: "Savings", kind: "cash", amount: 123_456.78, currency: "USD")
    @profile.regenerate_calendar_feed_token!

    get zakat_feed_url(token: @profile.calendar_feed_token)

    assert_response :success
    assert_no_match(/123/, response.body.gsub(/DTSTAMP:\S+/, ""))
    assert_no_match(/\$|USD/, response.body)
  end

  test "a new link stops the old one working, and turning it off stops both" do
    @profile.regenerate_calendar_feed_token!
    old_token = @profile.calendar_feed_token
    sign_in @admin

    post zakat_calendar_feed_url
    new_token = @profile.reload.calendar_feed_token

    reset!
    get zakat_feed_url(token: old_token)
    assert_response :not_found
    get zakat_feed_url(token: new_token)
    assert_response :success

    sign_in @admin
    delete zakat_calendar_feed_url
    assert_nil @profile.reload.calendar_feed_token
    reset!
    get zakat_feed_url(token: new_token)
    assert_response :not_found
  end

  test "an unknown token is not found" do
    get zakat_feed_url(token: "nonsense")

    assert_response :not_found
  end

  test "the feed stops when the member turns preview features off" do
    @profile.regenerate_calendar_feed_token!
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))

    get zakat_feed_url(token: @profile.calendar_feed_token)

    assert_response :not_found
  end

  test "without a start date the feed has no event" do
    @profile.update!(hawl_start_on: nil)
    @profile.regenerate_calendar_feed_token!

    get zakat_feed_url(token: @profile.calendar_feed_token)

    assert_response :success
    assert_no_match(/BEGIN:VEVENT/, response.body)
  end
end
