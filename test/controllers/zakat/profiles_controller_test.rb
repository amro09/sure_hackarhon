require "test_helper"

class Zakat::ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "redirects users without preview access" do
    @member.update!(preferences: @member.preferences.merge("preview_features_enabled" => false))
    sign_in @member

    get new_zakat_profile_url

    assert_redirected_to root_path
  end

  test "a member creates their own settings" do
    sign_in @member
    get new_zakat_profile_url
    assert_response :success

    assert_difference "Zakat::Profile.count", 1 do
      post zakat_profile_url, params: { zakat_profile: { methodology: "maliki", nisab_basis: "silver", currency: "EUR", hawl_start_on: "2026-03-01" } }
    end

    assert_redirected_to zakat_path
    profile = @member.reload.zakat_profile
    assert_equal [ "maliki", "silver", "EUR", @member.family_id ], [ profile.methodology, profile.nisab_basis, profile.currency, profile.family_id ]
  end

  test "there is no silent default methodology" do
    sign_in @member

    assert_no_difference "Zakat::Profile.count" do
      post zakat_profile_url, params: { zakat_profile: { nisab_basis: "gold", currency: "USD" } }
    end

    assert_response :unprocessable_entity
  end

  test "custom rules are saved from the form" do
    sign_in @admin

    patch zakat_profile_url, params: { zakat_profile: {
      methodology: "custom", custom_base_methodology: "hanbali",
      rule_overrides: { debt_deduction: "due_within_year", jewelry_personal_use: "" }
    } }

    assert_redirected_to zakat_path
    profile = zakat_profiles(:admin).reload
    assert_equal({ "debt_deduction" => "due_within_year" }, profile.rule_overrides)
    assert_equal "exempt", profile.resolved_rules["jewelry_personal_use"]
  end

  test "edit only ever loads the signed-in member's own settings" do
    sign_in @member

    get edit_zakat_profile_url

    assert_redirected_to new_zakat_profile_path
  end

  test "a member who already has settings is sent to edit them" do
    sign_in @admin

    get new_zakat_profile_url

    assert_redirected_to edit_zakat_profile_path
  end

  test "reminder preferences are saved from settings" do
    sign_in @admin

    get edit_zakat_profile_url
    assert_select "input[type=checkbox][name='zakat_profile[notify_unpaid]']"

    patch zakat_profile_url, params: { zakat_profile: { notify_due: "0", notify_unpaid: "0", reminder_days_before: 14 } }

    assert_redirected_to zakat_path
    profile = zakat_profiles(:admin).reload
    assert_not profile.notify_due
    assert_not profile.notify_unpaid
    assert profile.notify_missing_info
    assert_equal 14, profile.reminder_days_before
  end

  test "reminder days outside 0 to 60 are refused" do
    sign_in @admin

    patch zakat_profile_url, params: { zakat_profile: { reminder_days_before: 61 } }

    assert_response :unprocessable_entity
    assert_equal 7, zakat_profiles(:admin).reload.reminder_days_before
  end
end
