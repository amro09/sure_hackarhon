# frozen_string_literal: true

require "test_helper"

class Api::V1::Zakat::CalculationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    @calculation = @profile.calculations.create!(calculation_attributes(hawl_end_on: Date.new(2026, 2, 18)))
    @older = @profile.calculations.create!(calculation_attributes(hawl_end_on: Date.new(2025, 3, 1), hawl_start_on: Date.new(2024, 3, 11)))
    @calculation.payments.create!(profile: @profile, amount: 200, currency: "USD", paid_on: Date.new(2026, 3, 1))

    @api_key = ApiKey.create!(user: @admin, name: "Zakat Read Key", scopes: [ "read" ], source: "web", display_key: "test_zr_#{SecureRandom.hex(8)}")
  end

  test "requires authentication" do
    get api_v1_zakat_calculations_url

    assert_response :unauthorized
  end

  test "lists the member's yearly records, newest first, with paid and remaining" do
    get api_v1_zakat_calculations_url, headers: api_headers(@api_key)

    assert_response :success
    records = JSON.parse(response.body)["calculations"]
    assert_equal [ @calculation.id, @older.id ], records.map { |record| record["id"] }
    assert_equal "500.0", records.first["zakat_due"]
    assert_equal "200.0", records.first["paid"]
    assert_equal "300.0", records.first["remaining"]
    assert_equal false, records.first["fully_paid"]
    assert_not records.first.key?("breakdown")
  end

  test "shows one record with its rules, breakdown, steps and prices" do
    get api_v1_zakat_calculation_url(@calculation), headers: api_headers(@api_key)

    assert_response :success
    record = JSON.parse(response.body)
    assert_equal @calculation.id, record["id"]
    assert_equal({ "jewelry_personal_use" => "zakatable" }, record["rules"])
    assert_equal [ { "name" => "Savings", "value" => "20000.0" } ], record["breakdown"]
    assert_equal [ { "key" => "total_assets" } ], record["steps"]
    assert_equal({ "gold" => { "per_gram" => "100.0" } }, record["prices"])
  end

  test "another member's record is a 404" do
    other = Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "shafii", nisab_basis: "silver")
    other_record = other.calculations.create!(calculation_attributes(hawl_end_on: Date.new(2026, 2, 18)))

    get api_v1_zakat_calculation_url(other_record), headers: api_headers(@api_key)
    assert_response :not_found

    get api_v1_zakat_calculations_url, headers: api_headers(@api_key)
    assert_not_includes JSON.parse(response.body)["calculations"].map { |record| record["id"] }, other_record.id
  end

  test "an unknown id is a 404" do
    get api_v1_zakat_calculation_url(SecureRandom.uuid), headers: api_headers(@api_key)

    assert_response :not_found
  end

  test "refuses users without preview features" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))

    get api_v1_zakat_calculations_url, headers: api_headers(@api_key)

    assert_response :forbidden
  end

  private
    def calculation_attributes(hawl_end_on:, hawl_start_on: Date.new(2025, 3, 1))
      {
        hawl_start_on: hawl_start_on, hawl_end_on: hawl_end_on, hijri_label: "1 Ramadan 1447 AH",
        methodology: "hanafi", rulebook_version: 1, nisab_basis: "gold", gold_price_per_gram: 100,
        silver_price_per_gram: 1, price_source: "live", prices_on: hawl_end_on, nisab_amount: 8500,
        total_assets: 20_000, total_deductions: 0, net_wealth: 20_000, rate: 0.025, zakat_due: 500, currency: "USD",
        rules: { "jewelry_personal_use" => "zakatable" },
        breakdown: [ { "name" => "Savings", "value" => "20000.0" } ],
        steps: [ { "key" => "prices", "prices" => { "gold" => { "per_gram" => "100.0" } } }, { "key" => "total_assets" } ]
      }
    end
end
