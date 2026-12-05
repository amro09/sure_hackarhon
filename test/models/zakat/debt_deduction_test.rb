require "test_helper"

class Zakat::DebtDeductionTest < ActiveSupport::TestCase
  Item = Zakat::AssetCollector::Item

  def debt(name, category, value, due: nil, due_source: nil, treatment: "auto", share: 1)
    Item.new(key: "manual:#{name}", source: :manual, name: name, category: category, side: :liability,
             value: value && BigDecimal(value.to_s), share: BigDecimal(share.to_s), treatment: treatment,
             due_within_year: due && BigDecimal(due.to_s), due_within_year_source: due_source)
  end

  setup do
    @items = [
      debt("Card", :short_term_debt, 1_000),
      debt("Mortgage", :long_term_debt, 200_000, due: 12_000, due_source: :schedule),
      debt("Car loan", :long_term_debt, 9_000),
      debt("Old IOU", :short_term_debt, 500, treatment: "exclude")
    ]
  end

  test "full deducts every debt the member counts" do
    deduction = Zakat::DebtDeduction.new(items: @items, rule: "full")

    assert_equal BigDecimal(210_000), deduction.total
    assert_equal :debt_deducted_in_full, deduction.lines.first.reason
    assert_equal "debt_deduction", deduction.lines.first.rule
    assert_equal :excluded_by_you, deduction.lines.last.reason
    assert_empty deduction.missing
  end

  test "none deducts nothing" do
    deduction = Zakat::DebtDeduction.new(items: @items, rule: "none")

    assert_equal 0, deduction.total
    assert deduction.lines.reject { |line| line.reason == :excluded_by_you }.all? { |line| line.reason == :debt_not_deducted }
  end

  test "due within the year deducts short-term debts and this year's part of long-term ones" do
    deduction = Zakat::DebtDeduction.new(items: @items, rule: "due_within_year")

    assert_equal BigDecimal(13_000), deduction.total
    mortgage = deduction.lines.find { |line| line.name == "Mortgage" }
    assert_equal [ BigDecimal(12_000), :debt_due_from_schedule ], [ mortgage.zakatable, mortgage.reason ]
    car = deduction.lines.find { |line| line.name == "Car loan" }
    assert_equal [ 0, false, :debt_due_unknown ], [ car.zakatable, car.included, car.reason ]
    assert_equal [ [ :due_within_year, "Car loan" ] ], deduction.missing.map { |info| [ info.key, info.name ] }
  end

  test "the amount due this year never exceeds the debt" do
    items = [ debt("Small loan", :long_term_debt, 300, due: 1_200, due_source: :user) ]

    assert_equal BigDecimal(300), Zakat::DebtDeduction.new(items: items, rule: "due_within_year").total
  end

  test "an unconvertible debt and an unclaimed shared debt are not deducted" do
    items = [ debt("Foreign card", :short_term_debt, nil), debt("Partner's card", :short_term_debt, 0, share: 0) ]
    deduction = Zakat::DebtDeduction.new(items: items, rule: "full")

    assert_equal 0, deduction.total
    assert_equal [ :no_rate, :not_your_share ], deduction.lines.map(&:reason)
  end

  test "currently due deducts only what the member confirms is due now" do
    items = [
      debt("Mortgage", :long_term_debt, 100_000, due: 12_000, due_source: :schedule).tap { |item| item.currently_due = BigDecimal(500) },
      debt("Card", :short_term_debt, 2_000).tap { |item| item.currently_due = BigDecimal(2_000) },
      debt("Car loan", :long_term_debt, 9_000).tap { |item| item.currently_due_suggestion = Money.new(300, "USD") }
    ]
    deduction = Zakat::DebtDeduction.new(items: items, rule: "currently_due")

    # The mortgage's yearly schedule and the car loan's suggestion are never used.
    assert_equal BigDecimal(2_500), deduction.total
    assert_equal :debt_currently_due, deduction.lines.first.reason
    car = deduction.lines.last
    assert_equal [ 0, false, :debt_currently_due_unknown ], [ car.zakatable, car.included, car.reason ]
    assert_equal [ [ :currently_due, "Car loan", true ] ], deduction.missing.map { |info| [ info.key, info.name, info.blocking ] }
  end

  test "a confirmed zero due now is a real zero, and never more than the debt" do
    items = [
      debt("Paid card", :short_term_debt, 800).tap { |item| item.currently_due = BigDecimal(0) },
      debt("Small loan", :long_term_debt, 300).tap { |item| item.currently_due = BigDecimal(1_000) }
    ]
    deduction = Zakat::DebtDeduction.new(items: items, rule: "currently_due")

    assert_equal BigDecimal(300), deduction.total
    assert_empty deduction.missing
  end

  test "assets are ignored" do
    asset = Item.new(key: "manual:cash", source: :manual, name: "Cash", category: :cash, side: :asset, value: BigDecimal(5), share: 1, treatment: "auto")

    assert_empty Zakat::DebtDeduction.new(items: [ asset ], rule: "full").lines
  end
end
