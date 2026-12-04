# frozen_string_literal: true

require "test_helper"

class Api::V1::Zakat::ManualAssetsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    @asset = @profile.manual_assets.create!(name: "Cash at home", kind: "cash", amount: 1000, currency: "USD")

    @api_key = ApiKey.create!(user: @admin, name: "Zakat RW Key", scopes: [ "read_write" ], source: "web", display_key: "test_zw_#{SecureRandom.hex(8)}")
    @read_only_key = ApiKey.create!(user: @admin, name: "Zakat Read Key", scopes: [ "read" ], source: "mobile", display_key: "test_zr_#{SecureRandom.hex(8)}")
  end

  test "requires authentication" do
    get api_v1_zakat_manual_assets_url

    assert_response :unauthorized
  end

  test "lists and shows the member's entries" do
    get api_v1_zakat_manual_assets_url, headers: api_headers(@read_only_key)
    assert_response :success
    assert_equal [ @asset.id ], JSON.parse(response.body)["manual_assets"].map { |asset| asset["id"] }

    get api_v1_zakat_manual_asset_url(@asset), headers: api_headers(@read_only_key)
    assert_response :success
    body = JSON.parse(response.body)
    assert_equal "Cash at home", body["name"]
    assert_equal "1000.0", body["amount"]
    assert_equal false, body["liability"]
  end

  test "creates gold by weight in the profile currency and a debt" do
    post api_v1_zakat_manual_assets_url, params: { manual_asset: { name: "Gold bar", kind: "gold", weight_grams: "50", purity: "0.875", usage: "investment" } },
         headers: api_headers(@api_key), as: :json
    assert_response :created
    gold = JSON.parse(response.body)
    assert_equal "USD", gold["currency"]
    assert_equal "50.0", gold["weight_grams"]
    assert_nil gold["amount"]

    post api_v1_zakat_manual_assets_url, params: { manual_asset: { name: "Car loan", kind: "long_term_debt", amount: "9000", due_within_year_amount: "3000" } },
         headers: api_headers(@api_key), as: :json
    assert_response :created
    debt = JSON.parse(response.body)
    assert_equal true, debt["liability"]
    assert_equal "3000.0", debt["due_within_year_amount"]
  end

  test "rejects invalid entries" do
    post api_v1_zakat_manual_assets_url, params: { manual_asset: { name: "Thing", kind: "spaceship", amount: "1" } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity

    post api_v1_zakat_manual_assets_url, params: { manual_asset: { name: "Gold", kind: "gold" } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity

    post api_v1_zakat_manual_assets_url, params: { manual_asset: { name: "Stock", kind: "business_inventory", amount: "5", usage: "personal_jewelry" } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity

    post api_v1_zakat_manual_assets_url, params: { name: "Bare" }, headers: api_headers(@api_key)
    assert_response :bad_request
  end

  test "updates and deletes an entry" do
    patch api_v1_zakat_manual_asset_url(@asset), params: { manual_asset: { amount: "1500" } }, headers: api_headers(@api_key), as: :json
    assert_response :success
    assert_equal BigDecimal(1500), @asset.reload.amount

    patch api_v1_zakat_manual_asset_url(@asset), params: { manual_asset: { amount: "-1" } }, headers: api_headers(@api_key), as: :json
    assert_response :unprocessable_entity

    assert_difference -> { @profile.manual_assets.count }, -1 do
      delete api_v1_zakat_manual_asset_url(@asset), headers: api_headers(@api_key)
    end
    assert_response :no_content
  end

  test "a read-only key and a guest cannot write" do
    post api_v1_zakat_manual_assets_url, params: { manual_asset: { name: "Cash", kind: "cash", amount: "1" } }, headers: api_headers(@read_only_key), as: :json
    assert_response :forbidden

    delete api_v1_zakat_manual_asset_url(@asset), headers: api_headers(@read_only_key)
    assert_response :forbidden

    @admin.update!(role: "guest")
    patch api_v1_zakat_manual_asset_url(@asset), params: { manual_asset: { amount: "2" } }, headers: api_headers(@api_key), as: :json
    assert_response :forbidden
    assert_equal BigDecimal(1000), @asset.reload.amount
  end

  test "another member's entries are a 404 and never listed" do
    other = Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "shafii", nisab_basis: "silver")
    other_asset = other.manual_assets.create!(name: "Private gold", kind: "gold", amount: 5000, currency: "USD")

    get api_v1_zakat_manual_asset_url(other_asset), headers: api_headers(@api_key)
    assert_response :not_found

    patch api_v1_zakat_manual_asset_url(other_asset), params: { manual_asset: { amount: "1" } }, headers: api_headers(@api_key), as: :json
    assert_response :not_found

    delete api_v1_zakat_manual_asset_url(other_asset), headers: api_headers(@api_key)
    assert_response :not_found
    assert other_asset.reload

    get api_v1_zakat_manual_assets_url, headers: api_headers(@api_key)
    assert_not_includes JSON.parse(response.body)["manual_assets"].map { |asset| asset["id"] }, other_asset.id
  end
end
