# A what-if run of the calculator for one member: other values for their
# items, hypothetical assets and debts, other metal prices, and the same
# inputs under each of the four schools, beside the real figures. It reads
# only; nothing is saved.
class Zakat::Simulation
  EXTRA_KINDS = %w[cash gold silver stocks business_inventory receivable short_term_debt long_term_debt].freeze
  DEBT_KINDS = %w[short_term_debt long_term_debt].freeze
  MAX_EXTRA = 10
  MAX_AMOUNT = BigDecimal("1e15")

  Extra = Data.define(:name, :kind, :amount, :due_within_year)
  Comparison = Data.define(:methodology, :result, :change)

  attr_reader :profile, :date, :errors

  def initialize(profile, params = {}, date: Date.current)
    @profile = profile
    @date = date
    @params = params.to_h.deep_stringify_keys
    @errors = []
    parse!
  end

  attr_reader :item_values, :prices, :extras

  def active?
    item_values.any? || prices.any? || extras.any?
  end

  def items
    collector.items
  end

  def real
    @real ||= calculator.result
  end

  def simulated
    @simulated ||= calculator(overrides).result
  end

  def change
    difference(simulated.zakat_due, real.zakat_due)
  end

  # Each school's preset on the same simulated inputs, with the member's own
  # Nisab basis and choices on questions the rulebook does not cover.
  def schools
    @schools ||= profile.rulebook.presets.map do |school|
      rules = profile.rulebook.resolve(school, overrides: profile.rule_overrides)
      result = calculator(overrides.merge(rules: rules, methodology: school)).result
      Comparison.new(methodology: school, result: result, change: difference(result.zakat_due, real.zakat_due))
    end
  end

  private
    def collector
      @collector ||= Zakat::AssetCollector.new(profile, date: date, hawl_start: hawl_start)
    end

    def hawl_start
      @hawl_start ||= profile.hawl_tracker(today: date).start_on
    end

    def calculator(overrides = {})
      Zakat::Calculator.new(profile, date: date, hawl_start: hawl_start, collector: collector, overrides: overrides)
    end

    def overrides
      @overrides ||= { item_values: item_values, prices: prices, extra_items: extra_items }
    end

    def difference(value, base)
      value && base && (value - base)
    end

    def parse!
      known = items.map(&:key)
      @item_values = @params.fetch("item_values", {}).to_h.each_with_object({}) do |(key, value), values|
        next if value.blank? || !known.include?(key)

        amount = amount(value, :item_value)
        values[key] = amount if amount
      end

      @prices = %w[gold silver].each_with_object({}) do |metal, values|
        raw = @params.dig("prices", metal)
        next if raw.blank?

        amount = amount(raw, :price)
        if amount&.positive?
          values[metal.to_sym] = amount
        elsif amount
          @errors << :price
        end
      end

      @extras = Array(@params.fetch("extras", {}).then { |extras| extras.is_a?(Hash) ? extras.values : extras }).first(MAX_EXTRA).filter_map do |extra|
        extra = extra.to_h
        next if extra["amount"].blank?

        kind = extra["kind"].to_s
        unless EXTRA_KINDS.include?(kind)
          @errors << :kind
          next
        end
        value = amount(extra["amount"], :extra)
        next unless value

        due = extra["due_within_year"].presence && amount(extra["due_within_year"], :extra)
        Extra.new(name: extra["name"].to_s.strip.first(100).presence || I18n.t("zakat.categories.#{kind}"), kind: kind, amount: value, due_within_year: due)
      end
      @errors.uniq!
    end

    def amount(raw, error)
      value = BigDecimal(raw.to_s.strip.delete(","))
      return value if value >= 0 && value < MAX_AMOUNT

      @errors << error
      nil
    rescue ArgumentError
      @errors << error
      nil
    end

    def extra_items
      @extra_items ||= extras.each_with_index.map do |extra, index|
        debt = DEBT_KINDS.include?(extra.kind)
        Zakat::AssetCollector::Item.new(
          key: "simulation:#{index}", source: :simulation, name: extra.name, category: extra.kind.to_sym,
          side: debt ? :liability : :asset, value: extra.amount, original: Money.new(extra.amount, profile.currency),
          share: BigDecimal(1), treatment: "auto",
          usage: { "gold" => "investment", "silver" => "investment", "business_inventory" => "trade" }[extra.kind],
          collectability: extra.kind == "receivable" ? "expected" : nil,
          due_within_year: extra.kind == "long_term_debt" ? extra.due_within_year : nil,
          due_within_year_source: extra.kind == "long_term_debt" && extra.due_within_year ? :user : nil
        )
      end
    end
end
