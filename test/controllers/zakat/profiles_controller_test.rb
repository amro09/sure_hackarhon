require "test_helper"

class Zakat::ProfilesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  def stub_live_prices
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: Date.current))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: Date.current))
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

  test "the basics save on their own, and the Hawl start date can stay empty" do
    sign_in @admin

    get edit_zakat_profile_url
    assert_select "section", text: /#{I18n.t("zakat.profiles.form.basics_heading")}/ do
      %w[methodology nisab_basis currency hawl_start_on].each { |field| assert_select "[name='zakat_profile[#{field}]']" }
    end

    patch zakat_profile_url, params: { zakat_profile: { methodology: "shafii", nisab_basis: "silver", currency: "EUR", hawl_start_on: "" } }

    assert_redirected_to zakat_path
    profile = zakat_profiles(:admin).reload
    assert_equal [ "shafii", "silver", "EUR", nil ], [ profile.methodology, profile.nisab_basis, profile.currency, profile.hawl_start_on ]
  end

  test "advanced settings are closed by default and keep every other field" do
    stub_live_prices
    sign_in @admin

    get edit_zakat_profile_url

    assert_response :success
    assert_select "details#zakat-advanced-settings:not([open])" do
      %w[custom_base_methodology manual_gold_price_per_gram manual_silver_price_per_gram manual_prices_on reminder_days_before
         notify_due notify_nisab_changes notify_missing_info notify_unpaid].each do |field|
        assert_select "[name='zakat_profile[#{field}]']"
      end
      assert_select "[name='zakat_profile[rule_overrides][debt_deduction]']"
      Zakat.open_scholar_choices.each_key { |key| assert_select "[name='zakat_profile[scholar_choices][#{key}]']" }
      assert_match I18n.t("zakat.profiles.form.methodology_note_heading", methodology: I18n.t("zakat.methodologies.palestine")), response.body
    end
  end

  test "advanced settings open when one of their fields has an error" do
    stub_live_prices
    sign_in @admin

    patch zakat_profile_url, params: { zakat_profile: { reminder_days_before: 61 } }

    assert_response :unprocessable_entity
    assert_select "details#zakat-advanced-settings[open]"
  end

  test "advanced settings stay closed when only a basic field has an error" do
    stub_live_prices
    sign_in @admin

    patch zakat_profile_url, params: { zakat_profile: { methodology: "" } }

    assert_response :unprocessable_entity
    assert_select "details#zakat-advanced-settings:not([open])"
  end

  test "advanced settings open for a custom methodology" do
    stub_live_prices
    zakat_profiles(:admin).update!(methodology: "custom", custom_base_methodology: "hanbali")
    sign_in @admin

    get edit_zakat_profile_url

    assert_select "details#zakat-advanced-settings[open]"
  end

  test "a missing metal price is shown as missing, with a link that opens the advanced section" do
    sign_in @admin

    get edit_zakat_profile_url

    assert_select "details#zakat-advanced-settings[open]"
    assert_select "a[href='#zakat_profile_manual_gold_price_per_gram'][data-action='zakat-settings#openAdvanced']", text: I18n.t("zakat.profiles.form.enter_price")
    assert_match I18n.t("zakat.shared.price_source.missing"), response.body
  end

  test "today's prices are shown read-only with their source" do
    stub_live_prices
    sign_in @admin

    get edit_zakat_profile_url

    assert_select "p[aria-label=?]", I18n.t("zakat.profiles.form.today_prices") do |line|
      assert_includes line.text, I18n.t("zakat.profiles.form.price_per_gram", price: "$100.00")
    end
    assert_match "XAU/USD", response.body
    assert_match "XAG/USD", response.body
    assert_select "a[data-action='zakat-settings#openAdvanced']", count: 0
  end

  test "the rules left to the member match the methodology" do
    stub_live_prices
    rulebook = Zakat::Rulebook.current
    sign_in @admin

    get edit_zakat_profile_url # hanafi
    rulebook.user_choice_rule_keys.each do |rule_key|
      shown = !rulebook.positioned?(rule_key, "hanafi")
      assert_select "[data-zakat-settings-target='rule'][data-rule-key='#{rule_key}']#{shown ? ":not([hidden])" : "[hidden]"}"
      assert_select "select[name='zakat_profile[rule_overrides][#{rule_key}]']#{shown ? ":not([disabled])" : "[disabled]"}"
      assert_select "[data-zakat-settings-target='rule'][data-rule-key='#{rule_key}'][data-positioned-in=?]",
                    rulebook.presets.select { |preset| rulebook.positioned?(rule_key, preset) }.join(" ")
    end
    assert rulebook.user_choice_rule_keys.any? { |rule_key| !rulebook.positioned?(rule_key, "hanafi") }

    zakat_profiles(:admin).update!(methodology: "palestine")
    get edit_zakat_profile_url
    assert_empty rulebook.unpositioned_rule_keys("palestine")
    rulebook.user_choice_rule_keys.each do |rule_key|
      assert_select "select[name='zakat_profile[rule_overrides][#{rule_key}]'][disabled]", 1, "a hidden rule submits nothing"
    end
    assert_select "[data-zakat-settings-target='rules'][hidden]"
  end

  test "a saved choice for a rule left to the member is kept and shown" do
    stub_live_prices
    zakat_profiles(:admin).update!(rule_overrides: { "restricted_funds" => "on_receipt" })
    sign_in @admin

    get edit_zakat_profile_url
    assert_select "select[name='zakat_profile[rule_overrides][restricted_funds]']:not([disabled]) option[selected][value='on_receipt']"

    patch zakat_profile_url, params: { zakat_profile: { nisab_basis: "silver" } }
    assert_equal({ "restricted_funds" => "on_receipt" }, zakat_profiles(:admin).reload.rule_overrides)
  end

  test "reminder days outside 0 to 60 are refused" do
    sign_in @admin

    patch zakat_profile_url, params: { zakat_profile: { reminder_days_before: 61 } }

    assert_response :unprocessable_entity
    assert_equal 7, zakat_profiles(:admin).reload.reminder_days_before
  end
end
