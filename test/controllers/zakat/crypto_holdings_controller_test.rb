require "test_helper"

class Zakat::CryptoHoldingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  def holding_params(**attrs)
    { name: "Cold wallet BTC", asset_id: "bitcoin", holding_ref: "Ledger", asset_class: "currency_like", holding_type: "spot",
      quantity: "0.04", purpose: "savings", ownership_percent: "100", access_status: "accessible", acquired_on: "2025-01-10",
      unit_price: "100000", price_currency: "USD", priced_on: Date.current.to_s, price_source: "Synthetic" }.merge(attrs)
  end

  def btc
    @profile.manual_assets.create!(name: "Admin's BTC", kind: "crypto", currency: "USD", asset_id: "bitcoin", holding_ref: "Ledger",
                                   asset_class: "currency_like", holding_type: "spot", quantity: 1)
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get new_zakat_crypto_holding_url
    assert_redirected_to root_path

    patch zakat_crypto_mode_url, params: { demo: "1" }
    assert_redirected_to root_path
    assert_not @profile.reload.crypto_demo_mode
  end

  test "adds a holding with ownership as a percentage, and an Other asset by its id" do
    sign_in @admin
    get new_zakat_crypto_holding_url
    assert_response :success
    assert_match "never asks for private keys", response.body

    assert_difference "@profile.manual_assets.crypto.count", 1 do
      post zakat_crypto_holdings_url, params: { zakat_manual_asset: holding_params }
    end
    assert_redirected_to zakat_assets_path
    holding = @profile.manual_assets.crypto.last
    assert_equal [ "bitcoin", BigDecimal("0.04"), BigDecimal(1), "crypto_nzf_draft_v1", "USD" ],
                 [ holding.asset_id, holding.quantity, holding.owned_share, holding.policy_id, holding.currency ]

    post zakat_crypto_holdings_url, params: { zakat_manual_asset: holding_params(asset_id: "other", other_asset_id: "Solana", holding_ref: "Exchange") }
    assert_equal "solana", @profile.manual_assets.crypto.find_by!(holding_ref: "Exchange").asset_id
  end

  test "T13 and T14 through the form: a duplicate holding or a negative quantity is refused" do
    sign_in @admin
    post zakat_crypto_holdings_url, params: { zakat_manual_asset: holding_params }

    assert_no_difference "@profile.manual_assets.count" do
      post zakat_crypto_holdings_url, params: { zakat_manual_asset: holding_params }
      assert_response :unprocessable_entity
      post zakat_crypto_holdings_url, params: { zakat_manual_asset: holding_params(holding_ref: "Other", quantity: "-1") }
      assert_response :unprocessable_entity
    end
  end

  test "the assets page shows Digital assets with each line's state, once" do
    btc
    @family = @admin.family
    @family.accounts.create!(name: "My exchange", balance: 1_000, currency: "USD", owner: @admin, accountable: Crypto.new)
    sign_in @admin

    get zakat_assets_url
    assert_response :success
    assert_match "Digital assets", response.body
    assert_match "Requires review", response.body
    assert_match "crypto_nzf_draft_v1", response.body
    doc = Nokogiri::HTML(response.body)
    owned = doc.css("[aria-label='#{I18n.t("zakat.assets.index.owned.title")}']")
    digital = doc.css("[aria-label='#{I18n.t("zakat.assets.digital.title")}']")
    assert owned.any?
    assert(owned.none? { |table| table.text.include?("My exchange") }, "not listed again among the accounts")
    assert_equal 1, digital.text.scan("My exchange").size, "listed once, in Digital assets"
  end

  test "the calculation page shows the crypto line for review under the draft policy" do
    btc
    sign_in @admin

    get zakat_calculator_url
    assert_response :success
    assert_match "Not counted; needs review before any amount can be final.", response.body
    assert_match "Draft crypto policy crypto_nzf_draft_v1", response.body
  end

  test "another member of the family cannot see, change or delete your holdings" do
    holding = btc
    Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "maliki", nisab_basis: "gold")
    sign_in @member

    get edit_zakat_crypto_holding_url(holding)
    assert_response :not_found
    patch zakat_crypto_holding_url(holding), params: { zakat_manual_asset: { quantity: "9" } }
    assert_response :not_found
    delete zakat_crypto_holding_url(holding)
    assert_response :not_found

    assert_equal BigDecimal(1), holding.reload.quantity
    get zakat_assets_url
    assert_no_match "Admin's BTC", response.body
  end

  test "a non-crypto entry cannot be reached through the crypto routes" do
    cash = @profile.manual_assets.create!(name: "Cash", kind: "cash", amount: 5, currency: "USD")
    sign_in @admin

    get edit_zakat_crypto_holding_url(cash)
    assert_response :not_found
  end

  test "the demo mode is changed only by its own action, and never while crypto handling is off" do
    sign_in @admin

    patch zakat_profile_url, params: { zakat_profile: { crypto_demo_mode: "1", notify_due: "1" } }
    assert_not @profile.reload.crypto_demo_mode, "the profile form does not accept the demo mode"

    ClimateControl.modify(ZAKAT_CRYPTO_ENABLED: "false") do
      patch zakat_crypto_mode_url, params: { demo: "1" }
      assert_response :not_found
      get new_zakat_crypto_holding_url
      assert_response :not_found
    end
    assert_not @profile.reload.crypto_demo_mode

    patch zakat_crypto_mode_url, params: { demo: "1" }
    assert_redirected_to zakat_assets_path
    assert @profile.reload.crypto_demo_mode

    patch zakat_crypto_mode_url, params: { demo: "0" }
    assert_not @profile.reload.crypto_demo_mode
  end
end
