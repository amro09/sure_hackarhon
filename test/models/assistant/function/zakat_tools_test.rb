require "test_helper"

class Assistant::Function::ZakatToolsTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_admin)
    @user.update!(preferences: (@user.preferences || {}).merge("preview_features_enabled" => true))
    @profile = zakat_profiles(:admin)
    stub_prices(gold: 100)
  end

  def stub_prices(gold:)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: gold * Zakat::TROY_OUNCE_GRAMS, date: Date.current)) if gold
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: Date.current))
  end

  def zakat_row_counts
    [ Zakat::Profile, Zakat::AccountSetting, Zakat::ManualAsset, Zakat::Calculation, Zakat::Payment ].map(&:count)
  end

  test "the tools are offered only to members with preview features on" do
    zakat_tools = [ Assistant::Function::GetZakatSummary, Assistant::Function::GetZakatRulings, Assistant::Function::GetZakatClassificationHelp ]

    assert_empty zakat_tools - Assistant.function_classes(@user)

    @user.update!(preferences: @user.preferences.merge("preview_features_enabled" => false))
    assert_empty zakat_tools & Assistant.function_classes(@user)
  end

  test "every description carries the ground rules" do
    [ Assistant::Function::GetZakatSummary, Assistant::Function::GetZakatRulings, Assistant::Function::GetZakatClassificationHelp ].each do |fn_class|
      assert_match "Never state a ruling", fn_class.description
      assert_match "ask the user", fn_class.description
    end
  end

  test "the summary is the member's own estimate with what decided each line" do
    result = Assistant::Function::GetZakatSummary.new(@user).call

    assert_equal "USD", result[:currency]
    assert_equal I18n.t("zakat.methodologies.hanafi"), result[:methodology]
    assert_equal 8500.0, result[:nisab]
    assert_equal I18n.t("zakat.shared.disclaimer"), result[:disclaimer]
    assert_equal %w[hanafi hanbali maliki], result[:rules]["debt_deduction"][:held_by].sort
    assert_equal "1 Ramadan 1447 AH", result[:hawl][:start_hijri]

    checking = result[:assets].find { |line| line[:name] == accounts(:depository).name }
    assert_equal I18n.t("zakat.categories.cash"), checking[:category]
    assert_equal 5000.0, checking[:counted]
    assert_equal "rulebook_rule", checking[:decided_by_type]
    assert checking[:reason].present?
  end

  test "the summary never fills in an estimate it cannot compute" do
    stub_prices(gold: nil)

    result = Assistant::Function::GetZakatSummary.new(@user).call

    assert_nil result[:zakat_due]
    assert_nil result[:nisab]
    assert_equal false, result[:complete]
    assert_equal({ missing: true }, result[:prices]["gold"])
    assert result[:missing_information].any? { |info| info[:blocking] && info[:message].include?(I18n.t("zakat.metals.gold")) }
  end

  test "without a profile or preview access the tools say so and stop" do
    member = users(:family_member)
    member.update!(preferences: (member.preferences || {}).merge("preview_features_enabled" => true))

    assert_equal "zakat_not_set_up", Assistant::Function::GetZakatSummary.new(member).call[:error]
    assert_equal "zakat_not_set_up", Assistant::Function::GetZakatClassificationHelp.new(member).call[:error]

    @user.update!(preferences: @user.preferences.merge("preview_features_enabled" => false))
    assert_equal "zakat_not_set_up", Assistant::Function::GetZakatSummary.new(@user).call[:error]
    assert_equal "zakat_not_available", Assistant::Function::GetZakatRulings.new(@user).call[:error]
  end

  test "a ruling where the schools differ comes with each position, the rulebook text and its references" do
    rulebook = Zakat::Rulebook.current

    result = Assistant::Function::GetZakatRulings.new(@user).call("topic" => "jewelry_personal_use")
    rule = result[:rules].sole

    assert_equal "differs", rule[:status]
    assert_equal rulebook.rule("jewelry_personal_use")["note"], rule[:rulebook_text]
    assert_equal "zakatable", rule[:applied_for_you]
    assert_equal [ "hanafi" ], rule[:options].find { |option| option[:option] == "zakatable" }[:held_by]
    assert_equal rulebook.references_for_rule("jewelry_personal_use").map(&:url), rule[:references].map { |ref| ref[:url] }
    assert_nil result[:constants]
  end

  test "the contemporary debt option is labelled as such" do
    rule = Assistant::Function::GetZakatRulings.new(@user).call("topic" => "debt_deduction")[:rules].sole
    option = rule[:options].find { |entry| entry[:option] == "due_within_year" }

    assert option[:contemporary_opinion]
    assert_empty option[:held_by]
  end

  test "constants are general information" do
    constant = Assistant::Function::GetZakatRulings.new(@user).call("topic" => "gold_nisab_grams")[:constants].sole

    assert_equal "agreed", constant[:status]
    assert_equal 85, constant[:value]
  end

  test "every reference returned is one the rulebook lists" do
    result = Assistant::Function::GetZakatRulings.new(@user).call
    urls = (result[:constants] + result[:rules]).flat_map { |entry| entry[:references].map { |ref| ref[:url] } }

    assert urls.any?
    assert_empty urls - Zakat::Rulebook.current.all_references.map(&:url)
  end

  test "questions the rulebook does not cover are only choices, with the member's answer" do
    @profile.update!(scholar_choices: { "minor_accounts" => "include" })

    result = Assistant::Function::GetZakatRulings.new(@user).call("topic" => "not_covered")
    minor = result[:not_covered].find { |entry| entry[:key] == "minor_accounts" }

    assert_equal I18n.t("zakat.shared.not_covered"), minor[:status]
    assert_equal I18n.t("zakat.scholar_choices.minor_accounts.options.include"), minor[:your_choice]
    # Rulebook v2 answers Nisab continuity and money owed to the member
    # (nisab_continuity, receivables), so they are no longer listed as
    # questions the rulebook does not cover.
    assert_equal %w[advance_payments minor_accounts trade_goods_valuation], result[:not_covered].map { |entry| entry[:key] }.sort
    assert Zakat::Rulebook.current.rule?("nisab_continuity")
    assert Zakat::Rulebook.current.rule?("receivables")
  end

  test "an unknown topic is refused with the valid ones" do
    result = Assistant::Function::GetZakatRulings.new(@user).call("topic" => "crops")

    assert_equal "unknown_topic", result[:error]
    assert_includes result[:valid_topics], "debt_deduction"
  end

  test "classification help lists the items waiting for the member's input" do
    @profile.manual_assets.create!(name: "Loan to my brother", kind: "receivable", amount: 1200, currency: "USD")

    result = Assistant::Function::GetZakatClassificationHelp.new(@user).call
    item = result[:items].find { |entry| entry[:name] == "Loan to my brother" }

    assert item[:missing][:blocking]
    assert_equal I18n.t("zakat.missing.keys.collectability", name: "Loan to my brother"), item[:missing][:message]
    assert_equal Rails.application.routes.url_helpers.edit_zakat_manual_asset_path(@profile.manual_assets.sole), item[:change_on]
  end

  test "classification help finds an account by name and says what can be changed" do
    result = Assistant::Function::GetZakatClassificationHelp.new(@user).call("name" => "checking")
    item = result[:items].find { |entry| entry[:name] == accounts(:depository).name }

    assert_equal I18n.t("zakat.categories.cash"), item[:category]
    assert_equal Rails.application.routes.url_helpers.edit_zakat_account_setting_path(accounts(:depository).id), item[:change_on]
    assert item[:can_change].any? { |field| field.include?(I18n.t("zakat.treatments.exclude")) }
  end

  test "classification help never shows another member's entries" do
    member = users(:family_member)
    member.update!(preferences: (member.preferences || {}).merge("preview_features_enabled" => true))
    Zakat::Profile.create!(user: member, family: member.family, currency: "USD", methodology: "shafii", nisab_basis: "silver")
    @profile.manual_assets.create!(name: "Admin private gold", kind: "gold", amount: 900, currency: "USD", usage: "investment")

    result = Assistant::Function::GetZakatClassificationHelp.new(member).call("name" => "private gold")

    assert_equal 0, result[:matched]
    assert result[:note].present?
  end

  test "the tools write nothing" do
    before = zakat_row_counts

    Assistant::Function::GetZakatSummary.new(@user).call
    Assistant::Function::GetZakatRulings.new(@user).call
    Assistant::Function::GetZakatClassificationHelp.new(@user).call

    assert_equal before, zakat_row_counts
  end
end
