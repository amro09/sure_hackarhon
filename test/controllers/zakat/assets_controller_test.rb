require "test_helper"

class Zakat::AssetsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    @member_profile = Zakat::Profile.create!(user: @member, family: @member.family, currency: "USD", methodology: "shafii", nisab_basis: "gold")
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get zakat_assets_url

    assert_redirected_to root_path
  end

  test "a member without settings is sent to set up first" do
    @member_profile.destroy!
    sign_in @member

    get zakat_assets_url

    assert_redirected_to new_zakat_profile_path
  end

  test "lists the member's own accounts and the ones shared with them" do
    sign_in @member

    get zakat_assets_url

    assert_response :success
    assert_match accounts(:depository).name, response.body
    assert_no_match accounts(:investment).name, response.body
    assert_match I18n.t("zakat.assets.index.shared.title"), response.body
  end

  test "a member claims a share of a shared account" do
    sign_in @member

    get edit_zakat_account_setting_url(accounts(:depository))
    assert_response :success

    patch zakat_account_setting_url(accounts(:depository)), params: { zakat_account_setting: { ownership_percent: "40", treatment: "auto" } }

    assert_redirected_to zakat_assets_path
    assert_equal BigDecimal("0.4"), @member_profile.account_settings.find_by(account: accounts(:depository)).ownership_ratio
  end

  test "the owner confirms what is due now on a card, with the suggestion shown but not applied" do
    zakat_profiles(:admin).update!(methodology: "palestine")
    sign_in @admin

    get edit_zakat_account_setting_url(accounts(:credit_card))
    assert_response :success
    assert_match I18n.t("zakat.account_settings.edit.currently_due", currency: accounts(:credit_card).currency), response.body
    assert_nil zakat_profiles(:admin).account_settings.find_by(account: accounts(:credit_card))

    get zakat_assets_url
    assert_match I18n.t("zakat.assets.debts.currently_due"), response.body

    patch zakat_account_setting_url(accounts(:credit_card)), params: { zakat_account_setting: { treatment: "auto", currently_due_amount: "250" } }
    assert_redirected_to zakat_assets_path
    assert_equal BigDecimal(250), zakat_profiles(:admin).account_settings.find_by!(account: accounts(:credit_card)).currently_due_amount
  end

  test "claims above 100% are refused" do
    zakat_profiles(:admin).account_settings.create!(account: accounts(:depository), ownership_ratio: 0.8)
    sign_in @member

    patch zakat_account_setting_url(accounts(:depository)), params: { zakat_account_setting: { ownership_percent: "30" } }

    assert_response :unprocessable_entity
    assert_nil @member_profile.account_settings.find_by(account: accounts(:depository))
  end

  test "a member cannot touch an account they cannot access" do
    sign_in @member

    get edit_zakat_account_setting_url(accounts(:investment))
    assert_response :not_found

    patch zakat_account_setting_url(accounts(:investment)), params: { zakat_account_setting: { treatment: "include" } }
    assert_response :not_found
    assert_equal 0, Zakat::AccountSetting.where(account: accounts(:investment)).count
  end

  test "settings are saved on the member's own profile only" do
    sign_in @admin

    patch zakat_account_setting_url(accounts(:other_asset)), params: { zakat_account_setting: { intent: "investment", treatment: "include" } }

    assert_redirected_to zakat_assets_path
    setting = Zakat::AccountSetting.find_by!(account: accounts(:other_asset))
    assert_equal zakat_profiles(:admin), setting.profile
    assert_equal [ "investment", "include" ], [ setting.intent, setting.treatment ]
  end
end
