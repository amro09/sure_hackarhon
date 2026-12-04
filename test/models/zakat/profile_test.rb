require "test_helper"

class Zakat::ProfileTest < ActiveSupport::TestCase
  setup do
    @member = users(:family_member)
  end

  test "requires the user to choose a methodology and a Nisab basis" do
    profile = Zakat::Profile.build_for(@member)

    assert_not profile.valid?
    assert profile.errors.added?(:methodology, :inclusion, value: nil)
    assert profile.errors.added?(:nisab_basis, :inclusion, value: nil)
    assert_equal @member.family.currency, profile.currency
  end

  test "one profile per user" do
    duplicate = Zakat::Profile.build_for(users(:family_admin))
    duplicate.assign_attributes(methodology: "maliki", nisab_basis: "silver")

    assert_not duplicate.valid?
    assert duplicate.errors.added?(:user_id, :taken, value: users(:family_admin).id)
  end

  test "custom needs a base school and accepts only rulebook options" do
    profile = Zakat::Profile.build_for(@member)
    profile.assign_attributes(methodology: "custom", nisab_basis: "gold")
    assert_not profile.valid?
    assert profile.errors.include?(:custom_base_methodology)

    profile.custom_base_methodology = "shafii"
    profile.rule_overrides = { "debt_deduction" => "invented" }
    assert_not profile.valid?
    assert profile.errors.include?(:rule_overrides)

    profile.rule_overrides = { "debt_deduction" => "due_within_year" }
    assert profile.valid?
    profile.save!
    assert_equal "due_within_year", profile.resolved_rules["debt_deduction"]
    assert_equal "false", profile.resolved_rules["combine_for_nisab"]
  end

  test "a preset drops custom overrides" do
    profile = zakat_profiles(:admin)
    profile.update!(rule_overrides: { "debt_deduction" => "none" }, custom_base_methodology: "shafii")

    assert_equal({}, profile.reload.rule_overrides)
    assert_nil profile.custom_base_methodology
    assert_equal "full", profile.resolved_rules["debt_deduction"]
  end

  test "a preset keeps the member's choice on a rule it holds no position on" do
    profile = zakat_profiles(:admin)
    profile.update!(methodology: "hanafi", rule_overrides: { "debt_deduction" => "none", "restricted_funds" => "on_receipt" })

    assert_equal({ "restricted_funds" => "on_receipt" }, profile.reload.rule_overrides)
    assert_equal "on_receipt", profile.resolved_rules["restricted_funds"]
    assert_empty profile.unchosen_rules

    profile.update!(rule_overrides: {})
    assert_equal %w[restricted_funds], profile.unchosen_rules
  end

  test "palestine is a methodology preset and a custom base" do
    profile = zakat_profiles(:admin)

    assert profile.update(methodology: "palestine")
    assert_equal "currently_due", profile.reload.resolved_rules["debt_deduction"]
    assert profile.update(methodology: "custom", custom_base_methodology: "palestine")
  end

  test "rejects an unknown currency and unknown scholar choices" do
    profile = zakat_profiles(:admin)
    profile.currency = "ZZZ"
    profile.scholar_choices = { "pay_in_advance" => "yes" }

    assert_not profile.valid?
    assert profile.errors.include?(:currency)
    assert profile.errors.include?(:scholar_choices)
  end

  test "a manual price needs its date" do
    profile = zakat_profiles(:admin)
    profile.manual_gold_price_per_gram = 90

    assert_not profile.valid?
    assert profile.errors.include?(:manual_prices_on)
  end

  test "deleting the user deletes their Zakat data" do
    profile = zakat_profiles(:admin)
    profile.manual_assets.create!(name: "Cash at home", kind: "cash", amount: 100, currency: "USD")

    assert_difference [ "Zakat::Profile.count", "Zakat::ManualAsset.count" ], -1 do
      users(:family_admin).destroy
    end
  end
end
