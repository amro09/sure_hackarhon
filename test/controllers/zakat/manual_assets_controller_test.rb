require "test_helper"

class Zakat::ManualAssetsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get new_zakat_manual_asset_url

    assert_redirected_to root_path
  end

  test "adds an entry of every asset kind" do
    sign_in @admin
    get new_zakat_manual_asset_url(kind: "gold")
    assert_response :success

    Zakat::ManualAsset::ASSET_KINDS.each do |kind|
      assert_difference "@profile.manual_assets.count", 1, "#{kind} was not created" do
        post zakat_manual_assets_url, params: { zakat_manual_asset: { name: "My #{kind}", kind: kind, amount: "250", currency: "USD" } }
      end
      assert_redirected_to zakat_assets_path
    end
  end

  test "adds gold by weight, and clears fields that do not apply when the kind changes" do
    sign_in @admin

    post zakat_manual_assets_url, params: { zakat_manual_asset: { name: "Bangles", kind: "gold", weight_grams: "40", purity: "0.875", usage: "personal_jewelry", currency: "USD" } }
    asset = @profile.manual_assets.find_by!(name: "Bangles")
    assert_equal [ BigDecimal(40), BigDecimal("0.875"), "personal_jewelry" ], [ asset.weight_grams, asset.purity, asset.usage ]

    patch zakat_manual_asset_url(asset), params: { zakat_manual_asset: { kind: "cash", amount: "100", weight_grams: "40", usage: "personal_jewelry" } }

    assert_redirected_to zakat_assets_path
    asset.reload
    assert_equal "cash", asset.kind
    assert_nil asset.weight_grams
    assert_nil asset.usage
  end

  test "invalid entries are shown again with errors" do
    sign_in @admin

    assert_no_difference "Zakat::ManualAsset.count" do
      post zakat_manual_assets_url, params: { zakat_manual_asset: { name: "", kind: "cash", currency: "USD" } }
    end

    assert_response :unprocessable_entity
  end

  test "edits and deletes an entry" do
    asset = @profile.manual_assets.create!(name: "Shop stock", kind: "business_inventory", amount: 900, currency: "USD", usage: "trade")
    sign_in @admin

    get edit_zakat_manual_asset_url(asset)
    assert_response :success

    patch zakat_manual_asset_url(asset), params: { zakat_manual_asset: { amount: "1200", usage: "trade_waiting" } }
    assert_equal [ BigDecimal(1200), "trade_waiting" ], [ asset.reload.amount, asset.usage ]

    assert_difference "Zakat::ManualAsset.count", -1 do
      delete zakat_manual_asset_url(asset)
    end
    assert_redirected_to zakat_assets_path
  end

  test "another member of the family cannot see, change or delete your entries" do
    asset = @profile.manual_assets.create!(name: "Admin's gold", kind: "gold", amount: 5000, currency: "USD")
    Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "maliki", nisab_basis: "gold")
    sign_in @member

    get edit_zakat_manual_asset_url(asset)
    assert_response :not_found

    patch zakat_manual_asset_url(asset), params: { zakat_manual_asset: { amount: "1" } }
    assert_response :not_found

    delete zakat_manual_asset_url(asset)
    assert_response :not_found

    assert_equal BigDecimal(5000), asset.reload.amount

    get zakat_assets_url
    assert_no_match "Admin's gold", response.body
  end

  test "the assets page lists manual entries with what still needs input" do
    @profile.manual_assets.create!(name: "Loan to my brother", kind: "receivable", amount: 700, currency: "USD")
    sign_in @admin

    get zakat_assets_url

    assert_response :success
    assert_match "Loan to my brother", response.body
    assert_match I18n.t("zakat.missing.keys.collectability", name: "Loan to my brother"), response.body
  end

  test "adds short- and long-term debts and shows what is deducted under the member's rule" do
    sign_in @admin

    post zakat_manual_assets_url, params: { zakat_manual_asset: { name: "Owed to a friend", kind: "short_term_debt", amount: "400", currency: "USD" } }
    post zakat_manual_assets_url, params: { zakat_manual_asset: { name: "Family loan", kind: "long_term_debt", amount: "6000", due_within_year_amount: "1200", currency: "USD" } }

    assert_equal 2, @profile.manual_assets.liabilities.count
    assert_equal BigDecimal(1200), @profile.manual_assets.find_by!(name: "Family loan").due_within_year_amount

    get zakat_assets_url
    assert_response :success
    assert_match "Family loan", response.body
    assert_match I18n.t("zakat.reasons.debt_deducted_in_full"), response.body

    @profile.update!(methodology: "custom", custom_base_methodology: "hanafi", rule_overrides: { "debt_deduction" => "due_within_year" })
    get zakat_assets_url
    assert_match I18n.t("zakat.reasons.debt_due_from_you"), response.body
    assert_match I18n.t("zakat.rules.contemporary"), response.body
  end
end
