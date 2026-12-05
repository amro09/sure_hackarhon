# frozen_string_literal: true

require "test_helper"

class Api::V1::Zakat::PaymentsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    @calculation = @profile.calculations.create!(
      hawl_start_on: Date.new(2025, 3, 1), hawl_end_on: Date.new(2026, 2, 18), hijri_label: "1 Ramadan 1447 AH",
      methodology: "hanafi", rulebook_version: 1, nisab_basis: "gold", gold_price_per_gram: 100,
      silver_price_per_gram: 1, price_source: "live", prices_on: Date.new(2026, 2, 18), nisab_amount: 8500,
      total_assets: 20_000, total_deductions: 0, net_wealth: 20_000, rate: 0.025, zakat_due: 500, currency: "USD"
    )

    @api_key = ApiKey.create!(user: @admin, name: "Zakat RW Key", scopes: [ "read_write" ], source: "web", display_key: "test_zw_#{SecureRandom.hex(8)}")
    @read_only_key = ApiKey.create!(user: @admin, name: "Zakat Read Key", scopes: [ "read" ], source: "mobile", display_key: "test_zr_#{SecureRandom.hex(8)}")
  end

  test "requires authentication" do
    get api_v1_zakat_payments_url
    assert_response :unauthorized

    post api_v1_zakat_payments_url, params: { payment: { amount: 10 } }
    assert_response :unauthorized
  end

  test "lists the member's payments with pagination and a yearly-record filter" do
    linked = @profile.payments.create!(calculation: @calculation, amount: 200, currency: "USD", paid_on: Date.new(2026, 3, 1))
    unlinked = @profile.payments.create!(amount: 50, currency: "USD", paid_on: Date.new(2026, 4, 1))

    get api_v1_zakat_payments_url, headers: api_headers(@read_only_key)
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal [ unlinked.id, linked.id ], body["payments"].map { |payment| payment["id"] }
    assert_equal 2, body.dig("pagination", "total_count")

    get api_v1_zakat_payments_url, params: { calculation_id: @calculation.id }, headers: api_headers(@read_only_key)
    assert_equal [ linked.id ], JSON.parse(response.body)["payments"].map { |payment| payment["id"] }
  end

  test "an invalid filter is a 422" do
    get api_v1_zakat_payments_url, params: { calculation_id: "not-a-uuid" }, headers: api_headers(@api_key)

    assert_response :unprocessable_entity
  end

  test "records a payment against a yearly record" do
    assert_difference -> { @profile.payments.count }, 1 do
      post api_v1_zakat_payments_url, params: { payment: {
        calculation_id: @calculation.id, amount: "200", paid_on: "2026-03-01",
        beneficiary: "Local food bank", beneficiary_category: "poor", note: "First part"
      } }, headers: api_headers(@api_key), as: :json
    end

    assert_response :created
    body = JSON.parse(response.body)
    assert_equal @calculation.id, body["calculation_id"]
    assert_equal "USD", body["currency"]
    assert_equal "poor", body["beneficiary_category"]
    assert_equal BigDecimal(300), @calculation.reload.remaining_money.amount
  end

  test "a payment recorded from a transaction takes its amount and date" do
    entry = entries(:transaction)

    post api_v1_zakat_payments_url, params: { payment: { transaction_id: entry.entryable_id } }, headers: api_headers(@api_key), as: :json

    assert_response :created
    body = JSON.parse(response.body)
    assert_equal entry.entryable_id, body["transaction_id"]
    assert_equal entry.amount.abs, BigDecimal(body["amount"])
    assert_equal entry.date.iso8601, body["paid_on"]
  end

  test "rejects invalid payments" do
    post api_v1_zakat_payments_url, params: { payment: { amount: "-5", paid_on: "2026-03-01" } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity
    assert_equal "validation_failed", JSON.parse(response.body)["error"]

    post api_v1_zakat_payments_url, params: { payment: { amount: "5", paid_on: "2026-03-01", beneficiary_category: "friends" } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity

    post api_v1_zakat_payments_url, params: { payment: { amount: "5", paid_on: "2026-03-01", transaction_id: "nope" } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity

    post api_v1_zakat_payments_url, params: { payment: { amount: "5", currency: "EUR", paid_on: "2026-03-01", calculation_id: @calculation.id } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity

    post api_v1_zakat_payments_url, params: { amount: "5" }, headers: api_headers(@api_key)
    assert_response :bad_request
  end

  test "a read-only key and a guest cannot record payments" do
    post api_v1_zakat_payments_url, params: { payment: { amount: "5", paid_on: "2026-03-01" } }, headers: api_headers(@read_only_key), as: :json
    assert_response :forbidden

    @admin.update!(role: "guest")
    post api_v1_zakat_payments_url, params: { payment: { amount: "5", paid_on: "2026-03-01" } }, headers: api_headers(@api_key), as: :json
    assert_response :forbidden
    assert_equal 0, @profile.payments.count
  end

  test "cannot use another member's yearly record or see their payments" do
    other = Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "shafii", nisab_basis: "silver")
    other_record = other.calculations.create!(@calculation.attributes.except("id", "profile_id", "created_at", "updated_at"))
    other_payment = other.payments.create!(amount: 10, currency: "USD", paid_on: Date.new(2026, 3, 1))

    post api_v1_zakat_payments_url, params: { payment: { amount: "5", paid_on: "2026-03-01", calculation_id: other_record.id } }, headers: api_headers(@api_key), as: :json
    assert_response :not_found
    assert_equal 0, @profile.payments.count

    get api_v1_zakat_payments_url, headers: api_headers(@api_key)
    assert_not_includes JSON.parse(response.body)["payments"].map { |payment| payment["id"] }, other_payment.id
  end
end
