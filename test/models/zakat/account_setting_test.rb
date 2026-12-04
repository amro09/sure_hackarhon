require "test_helper"

class Zakat::AccountSettingTest < ActiveSupport::TestCase
  setup do
    @admin_profile = zakat_profiles(:admin)
    @member_profile = Zakat::Profile.create!(user: users(:family_member), family: families(:dylan_family), currency: "USD", methodology: "shafii", nisab_basis: "gold")
    @shared = accounts(:depository) # owned by family_admin, shared with family_member
  end

  test "the owner counts everything nobody else has claimed; a shared member counts nothing" do
    owner_setting = @admin_profile.account_settings.build(account: @shared)
    member_setting = @member_profile.account_settings.build(account: @shared)

    assert_equal 1, owner_setting.effective_ratio
    assert_equal 0, member_setting.effective_ratio

    member_setting.update!(ownership_ratio: 0.4)

    assert_equal BigDecimal("0.6"), owner_setting.effective_ratio
    assert_equal BigDecimal("0.4"), member_setting.effective_ratio
  end

  test "shares on one account never total more than 100% across the family" do
    @member_profile.account_settings.create!(account: @shared, ownership_ratio: 0.5)
    owner_setting = @admin_profile.account_settings.build(account: @shared, ownership_ratio: 0.6)

    assert_not owner_setting.valid?
    assert owner_setting.errors.added?(:ownership_ratio, :shares_exceed_total, available: "50.0")

    owner_setting.ownership_ratio = 0.5
    assert owner_setting.valid?
  end

  test "a member cannot hold a setting for an account they cannot access" do
    private_account = families(:dylan_family).accounts.create!(
      name: "Admin's own savings", balance: 100, currency: "USD", owner: users(:family_admin),
      accountable: Depository.new
    )
    setting = @member_profile.account_settings.build(account: private_account, treatment: "include")

    assert_not setting.valid?
    assert setting.errors.include?(:account)
  end

  test "treatment and intent come from fixed lists" do
    setting = @admin_profile.account_settings.build(account: @shared, treatment: "maybe", intent: "hoarding")

    assert_not setting.valid?
    assert setting.errors.include?(:treatment)
    assert setting.errors.include?(:intent)
  end

  test "deleting an account deletes its Zakat settings" do
    @admin_profile.account_settings.create!(account: accounts(:other_asset), intent: "investment")

    assert_difference "Zakat::AccountSetting.count", -1 do
      accounts(:other_asset).destroy
    end
  end
end
