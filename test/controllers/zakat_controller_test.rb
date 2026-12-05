require "test_helper"

class ZakatControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:family_admin)
    @member = users(:family_member)
    [ @admin, @member ].each { |user| user.update!(preferences: (user.preferences || {}).merge("preview_features_enabled" => true)) }
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "redirects users without preview access" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    sign_in @admin

    get zakat_url

    assert_redirected_to root_path
    assert_match(/preview/i, flash[:alert])
  end

  test "shows the set-up empty state to a member without settings" do
    sign_in @member

    get zakat_url

    assert_response :success
    assert_select "a[href=?]", new_zakat_profile_path
    assert_match I18n.t("zakat.shared.disclaimer").squish.first(40), response.body.squish
  end

  test "shows the dashboard with the Nisab marked missing when no price exists" do
    sign_in @admin

    get zakat_url

    assert_response :success
    assert_match I18n.t("zakat.dashboard.overview.prices_missing_title"), response.body
    assert_match "Hanafi", response.body
  end

  test "the dashboard discloses its sources and assumptions and links the rule references" do
    Zakat::Profile.find_by!(user: @admin).update!(methodology: "palestine")
    sign_in @admin

    get zakat_url

    assert_response :success
    assert_match I18n.t("zakat.dashboard.sources.title"), response.body
    assert_select "a[href=?]", zakat_calculator_path(anchor: "zakat-rules")
    references = Zakat::Rulebook.current.references_for_methodology("palestine")
    assert references.any?(&:link?)
    references.each do |reference|
      if reference.link?
        assert_select "a[href=?]", reference.url
      else
        assert_select "span", text: reference.title
        assert_select "a", text: reference.title, count: 0
      end
    end
  end

  test "the nav shows the Zakat entry only with preview access" do
    sign_in @admin
    get root_url
    assert_select "a[href=?]", zakat_path

    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))
    get root_url
    assert_select "a[href=?]", zakat_path, count: 0
  end

  test "the dashboard shows the same reminders the emails send" do
    travel_to Date.new(2027, 2, 5) do
      sign_in @admin
      get zakat_url
    end

    assert_response :success
    assert_match I18n.t("zakat.reminders.due_soon.title"), response.body
  end

  test "the dashboard shows paid and unpaid amounts for the last yearly record" do
    profile = zakat_profiles(:admin)
    record = profile.calculations.create!(
      hawl_start_on: Date.new(2025, 3, 1), hawl_end_on: Date.new(2026, 2, 18), hijri_label: "1 Ramadan 1447 AH",
      methodology: "hanafi", rulebook_version: 1, nisab_basis: "gold", gold_price_per_gram: 100,
      silver_price_per_gram: 1, price_source: "live", prices_on: Date.new(2026, 2, 18), nisab_amount: 8500,
      total_assets: 20_000, total_deductions: 0, net_wealth: 20_000, rate: 0.025, zakat_due: 500, currency: "USD"
    )
    profile.payments.create!(calculation: record, amount: 120, currency: "USD", paid_on: Date.new(2026, 3, 1))
    sign_in @admin

    get zakat_url

    assert_response :success
    assert_match I18n.t("zakat.dashboard.overview.last_record", hijri: "1 Ramadan 1447 AH"), response.body
    assert_match "$120.00", response.body
    assert_match "$380.00", response.body
  end
end
