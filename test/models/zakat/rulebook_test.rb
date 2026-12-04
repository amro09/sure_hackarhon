require "test_helper"

class Zakat::RulebookTest < ActiveSupport::TestCase
  setup do
    @rulebook = Zakat::Rulebook.current
  end

  test "loads constants from config/zakat/rulebook.yml" do
    assert_equal 1, @rulebook.version
    assert_equal BigDecimal("0.025"), @rulebook.rate
    assert_equal BigDecimal(85), @rulebook.gold_nisab_grams
    assert_equal BigDecimal(595), @rulebook.silver_nisab_grams
    assert_equal BigDecimal(595), @rulebook.nisab_grams("silver")
  end

  test "resolves every preset to its listed positions" do
    hanafi = @rulebook.resolve("hanafi")
    assert_equal "zakatable", hanafi["jewelry_personal_use"]
    assert_equal "full", hanafi["debt_deduction"]
    assert_equal "join_hawl", hanafi["acquired_during_hawl"]

    shafii = @rulebook.resolve("shafii")
    assert_equal "exempt", shafii["jewelry_personal_use"]
    assert_equal "none", shafii["debt_deduction"]
    assert_equal "false", shafii["combine_for_nisab"]

    assert_equal "on_sale", @rulebook.resolve("maliki")["trade_goods_waiting"]
    assert_equal "separate_hawl", @rulebook.resolve("hanbali")["acquired_during_hawl"]
  end

  test "custom starts from its base and accepts only listed options" do
    rules = @rulebook.resolve("custom", base: "hanafi", overrides: { "debt_deduction" => "due_within_year", "jewelry_personal_use" => "made_up", "unknown_rule" => "x" })

    assert_equal "due_within_year", rules["debt_deduction"]
    assert_equal "zakatable", rules["jewelry_personal_use"]
    assert_not rules.key?("unknown_rule")
  end

  test "custom without a base is rejected" do
    assert_raises(ArgumentError) { @rulebook.resolve("custom") }
    assert_raises(ArgumentError) { @rulebook.resolve("zahiri") }
  end

  test "labels a contemporary option that no school holds" do
    assert @rulebook.contemporary?("debt_deduction", "due_within_year")
    assert_empty @rulebook.schools_holding("debt_deduction", "due_within_year")
    assert_equal %w[maliki shafii hanbali], @rulebook.schools_holding("jewelry_personal_use", "exempt")
  end

  test "every rule and constant cites references that exist" do
    @rulebook.rule_keys.each do |key|
      refs = @rulebook.references_for_rule(key)
      assert refs.any?, "#{key} has no references"
      refs.each { |ref| assert_match %r{\Ahttps://}, ref.url }
    end
    @rulebook.constant_keys.each { |key| assert @rulebook.references_for_constant(key).any? }
  end

  test "every option has a label in the locale" do
    @rulebook.rule_keys.each do |key|
      assert I18n.exists?("zakat.rules.#{key}.title"), "missing title for #{key}"
      @rulebook.options_for(key).each do |option|
        assert I18n.exists?("zakat.rules.#{key}.options.#{option}"), "missing label for #{key}.#{option}"
      end
    end
  end
end
