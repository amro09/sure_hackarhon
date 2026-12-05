require "test_helper"

class Zakat::RulebookTest < ActiveSupport::TestCase
  setup do
    @rulebook = Zakat::Rulebook.current
  end

  test "loads constants from config/zakat/rulebook.yml" do
    assert_equal 2, @rulebook.version
    assert_equal BigDecimal("0.025"), @rulebook.rate
    assert_equal BigDecimal(85), @rulebook.gold_nisab_grams
    assert_equal BigDecimal(595), @rulebook.silver_nisab_grams
    assert_equal BigDecimal(595), @rulebook.nisab_grams("silver")
  end

  test "lists palestine first among the methodologies, with no default" do
    assert_equal %w[palestine hanafi maliki shafii hanbali custom], @rulebook.methodologies
    assert_equal Zakat::METHODOLOGY_PRESETS, @rulebook.presets
  end

  test "resolves every preset to its listed positions" do
    hanafi = @rulebook.resolve("hanafi")
    assert_equal "zakatable", hanafi["jewelry_personal_use"]
    assert_equal "full", hanafi["debt_deduction"]
    assert_equal "join_hawl", hanafi["acquired_during_hawl"]
    assert_equal "start_and_end", hanafi["nisab_continuity"]

    shafii = @rulebook.resolve("shafii")
    assert_equal "exempt", shafii["jewelry_personal_use"]
    assert_equal "none", shafii["debt_deduction"]
    assert_equal "false", shafii["combine_for_nisab"]
    assert_equal "continuous", shafii["nisab_continuity"]

    assert_equal "on_sale", @rulebook.resolve("maliki")["trade_goods_waiting"]
    assert_equal "on_receipt", @rulebook.resolve("maliki")["receivables"]
    assert_equal "separate_hawl", @rulebook.resolve("hanbali")["acquired_during_hawl"]
  end

  test "resolves the palestine methodology from rulebook v2" do
    palestine = @rulebook.resolve("palestine")

    assert_equal "exempt", palestine["jewelry_personal_use"]
    assert_equal "currently_due", palestine["debt_deduction"]
    assert_equal "true", palestine["combine_for_nisab"]
    assert_equal "continuous", palestine["nisab_continuity"]
    assert_equal "join_hawl", palestine["acquired_during_hawl"]
    assert_equal "annual", palestine["trade_goods_waiting"]
    assert_equal "on_receipt", palestine["restricted_funds"]
    assert_equal "zakatable_annually", palestine["receivables"]
  end

  test "a rule a methodology holds no position on resolves to nil until the user chooses" do
    %w[hanafi maliki shafii hanbali].each do |school|
      assert_nil @rulebook.position("restricted_funds", school)
      assert_nil @rulebook.resolve(school)["restricted_funds"], "#{school} must not default restricted_funds"
    end
    assert_equal %w[restricted_funds], @rulebook.user_choice_rule_keys
    assert_equal %w[restricted_funds], @rulebook.unpositioned_rule_keys("hanafi")
    assert_empty @rulebook.unpositioned_rule_keys("palestine")
  end

  test "a preset takes the user's choice only where it holds no position" do
    rules = @rulebook.resolve("hanafi", overrides: { "restricted_funds" => "annual_accessible_value", "debt_deduction" => "none" })

    assert_equal "annual_accessible_value", rules["restricted_funds"]
    assert_equal "full", rules["debt_deduction"], "a preset's own position is never overridden"

    palestine = @rulebook.resolve("palestine", overrides: { "restricted_funds" => "annual_accessible_value" })
    assert_equal "on_receipt", palestine["restricted_funds"]
  end

  test "custom starts from its base and accepts only listed options" do
    rules = @rulebook.resolve("custom", base: "hanafi", overrides: { "debt_deduction" => "due_within_year", "jewelry_personal_use" => "made_up", "unknown_rule" => "x" })

    assert_equal "due_within_year", rules["debt_deduction"]
    assert_equal "zakatable", rules["jewelry_personal_use"]
    assert_not rules.key?("unknown_rule")
  end

  test "custom can start from palestine" do
    rules = @rulebook.resolve("custom", base: "palestine", overrides: { "debt_deduction" => "full" })

    assert_equal "full", rules["debt_deduction"]
    assert_equal "on_receipt", rules["restricted_funds"]
  end

  test "custom without a base is rejected" do
    assert_raises(ArgumentError) { @rulebook.resolve("custom") }
    assert_raises(ArgumentError) { @rulebook.resolve("zahiri") }
  end

  test "labels a contemporary option that no school holds" do
    assert @rulebook.contemporary?("debt_deduction", "due_within_year")
    assert_empty @rulebook.schools_holding("debt_deduction", "due_within_year")
    assert_equal %w[maliki shafii hanbali palestine], @rulebook.schools_holding("jewelry_personal_use", "exempt")
    assert_equal %w[palestine], @rulebook.schools_holding("debt_deduction", "currently_due")
    assert_empty @rulebook.schools_holding("restricted_funds", nil)
  end

  test "has a methodology note with references for palestine" do
    note = @rulebook.methodology_note("palestine")

    assert_match "Fatwa 886", note["summary"]
    assert_equal %w[ps_nisab_886 ps_scholar_answers], @rulebook.references_for_methodology("palestine").map(&:key)
    assert_nil @rulebook.methodology_note("hanafi")
    assert_empty @rulebook.references_for_methodology("hanafi")
  end

  test "every rule and constant cites references that exist" do
    @rulebook.rule_keys.each do |key|
      refs = @rulebook.references_for_rule(key)
      assert refs.any?, "#{key} has no references"
      refs.each { |ref| assert_reference_reachable ref }
    end
    @rulebook.constant_keys.each { |key| assert @rulebook.references_for_constant(key).any? }
    @rulebook.all_references.each { |ref| assert_reference_reachable ref }
  end

  test "the scholar answers have no url, so they are shown as text and never as a broken link" do
    ref = @rulebook.all_references.find { |reference| reference.key == "ps_scholar_answers" }

    assert_nil ref.url
    assert_not ref.link?
  end

  test "the palestine summary states no threshold without a cited source" do
    assert_no_match(/JOD|7,000/, @rulebook.methodology_note("palestine")["summary"])
  end

  test "every option has a label in the locale" do
    @rulebook.rule_keys.each do |key|
      assert I18n.exists?("zakat.rules.#{key}.title"), "missing title for #{key}"
      @rulebook.options_for(key).each do |option|
        assert I18n.exists?("zakat.rules.#{key}.options.#{option}"), "missing label for #{key}.#{option}"
      end
    end
    @rulebook.methodologies.each { |m| assert I18n.exists?("zakat.methodologies.#{m}"), "missing label for #{m}" }
  end

  private
    # A reference is a public https page, or has no url at all (the scholar
    # answers, not published online) and is shown as plain text. A repository
    # path is not a url: it would render as a broken link.
    def assert_reference_reachable(ref)
      assert ref.title.present?, "#{ref.key} has no title"
      assert ref.publisher.present?, "#{ref.key} has no publisher"
      return assert_not(ref.link?, "#{ref.key} has no url but would be linked") if ref.url.nil?

      assert_match(%r{\Ahttps://}, ref.url)
      assert ref.link?
    end
end
