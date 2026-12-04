# What the member's debts take off their Zakatable wealth under the
# debt_deduction rule: every debt (full), nothing (none), only what is already
# due and unpaid as the member confirms it (currently_due), or short-term debts
# plus the part of long-term debts due in the coming year (due_within_year,
# a contemporary opinion the rulebook labels as such).
class Zakat::DebtDeduction
  RULE = "debt_deduction".freeze

  attr_reader :rule

  def initialize(items:, rule:)
    @items = items.select(&:liability?)
    @rule = rule.to_s
  end

  def lines
    @lines ||= @items.map { |item| line_for(item) }
  end

  def total
    lines.select(&:included).sum(BigDecimal(0)) { |line| line.zakatable }
  end

  # Debts whose deductible amount is unknown under the rule: the coming year's
  # part of a long-term debt (due_within_year), or what is already due on any
  # debt (currently_due). A blank figure is missing information, never zero.
  def missing
    case rule
    when "due_within_year"
      @items.select { |item| counted?(item) && item.category == :long_term_debt && item.due_within_year.nil? }.map do |item|
        Zakat::AssetCollector::MissingInfo.new(key: :due_within_year, item_key: item.key, name: item.name, blocking: true)
      end
    when "currently_due"
      @items.select { |item| counted?(item) && item.currently_due.nil? }.map do |item|
        Zakat::AssetCollector::MissingInfo.new(key: :currently_due, item_key: item.key, name: item.name, blocking: true)
      end
    else
      []
    end
  end

  private
    def counted?(item)
      item.treatment != "exclude" && !item.value.nil? && item.share.to_d.positive?
    end

    def line_for(item)
      if item.share.to_d.zero?
        build(item, 0, false, :user_choice, :not_your_share)
      elsif item.treatment == "exclude"
        build(item, 0, false, :user_choice, :excluded_by_you)
      elsif item.value.nil?
        build(item, 0, false, :app_default, :no_rate)
      else
        by_rule(item)
      end
    end

    def by_rule(item)
      case rule
      when "none"
        build(item, 0, false, RULE, :debt_not_deducted)
      when "full"
        build(item, item.value, true, RULE, :debt_deducted_in_full)
      when "due_within_year"
        if item.category == :short_term_debt
          build(item, item.value, true, RULE, :debt_short_term)
        elsif item.due_within_year.nil?
          build(item, 0, false, RULE, :debt_due_unknown)
        else
          amount = [ item.due_within_year, item.value ].min
          reason = item.due_within_year_source == :schedule ? :debt_due_from_schedule : :debt_due_from_you
          build(item, amount, true, RULE, reason)
        end
      when "currently_due"
        # Only what the member confirms is due and unpaid now. Future
        # instalments and interest not yet charged are never deducted.
        if item.currently_due.nil?
          build(item, 0, false, RULE, :debt_currently_due_unknown)
        else
          build(item, [ item.currently_due, item.value ].min, true, RULE, :debt_currently_due)
        end
      else
        raise ArgumentError, "unknown debt_deduction value #{rule.inspect}"
      end
    end

    def build(item, amount, included, rule_key, reason)
      Zakat::BreakdownLine.new(
        item_key: item.key, source: item.source, name: item.name, category: item.category, side: :liability,
        value: item.value, zakatable: BigDecimal(amount.to_s), included: included,
        rule: rule_key, reason: reason, pool: :money
      )
    end
end
