# frozen_string_literal: true

require "test_helper"

class Api::V1::Zakat::SummariesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    @profile.update!(manual_gold_price_per_gram: 100, manual_silver_price_per_gram: 1, manual_prices_on: Date.current)

    @api_key = ApiKey.create!(user: @admin, name: "Zakat Read Key", scopes: [ "read" ], source: "web", display_key: "test_zr_#{SecureRandom.hex(8)}")
  end

  test "requires authentication" do
    get api_v1_zakat_summary_url

    assert_response :unauthorized
  end

  test "returns the member's own estimate as the dashboard computes it" do
    get api_v1_zakat_summary_url, headers: api_headers(@api_key)

    assert_response :success
    body = JSON.parse(response.body)
    dashboard = Zakat::Dashboard.new(@profile)
    assert_equal "USD", body["currency"]
    assert_equal dashboard.result.total_assets.to_d.round(2).to_f, body["total_assets"]
    expected_due = dashboard.result.zakat_due&.to_d&.round(2)&.to_f
    expected_due.nil? ? assert_nil(body["zakat_due"]) : assert_equal(expected_due, body["zakat_due"])
    assert_equal dashboard.result.status.to_s, body["status"]
    assert_equal({ "per_gram" => 100.0, "source" => "manual", "provider" => nil, "date" => Date.current.iso8601 }, body.dig("prices", "gold").slice("per_gram", "source", "provider", "date"))
    assert body.key?("missing_information")
    assert body.key?("hawl")
    assert_equal I18n.t("zakat.shared.disclaimer"), body["disclaimer"]
    assert_not body.key?("pages")
  end

  test "a missing metal price leaves the estimate null, never zero" do
    @profile.update!(manual_gold_price_per_gram: nil, manual_silver_price_per_gram: nil, manual_prices_on: nil)

    get api_v1_zakat_summary_url, headers: api_headers(@api_key)

    assert_response :success
    body = JSON.parse(response.body)
    assert_nil body["zakat_due"]
    assert_equal true, body.dig("prices", "gold", "missing")
  end

  test "refuses users without preview features" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))

    get api_v1_zakat_summary_url, headers: api_headers(@api_key)

    assert_response :forbidden
    assert_equal "feature_disabled", JSON.parse(response.body)["error"]
  end

  test "is a 404 until the member sets up Zakat" do
    key = ApiKey.create!(user: @member, name: "Member Key", scopes: [ "read" ], source: "web", display_key: "test_zm_#{SecureRandom.hex(8)}")

    get api_v1_zakat_summary_url, headers: api_headers(key)

    assert_response :not_found
    assert_equal "zakat_not_set_up", JSON.parse(response.body)["error"]
  end
end
