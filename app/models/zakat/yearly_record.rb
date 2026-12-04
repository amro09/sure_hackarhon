# Saves the final calculation for a member's completed Hawl as a frozen
# Zakat::Calculation, once nothing blocks it: the Hawl has ended, both metal
# prices are known (the record keeps both) and no blocking information is
# missing, and the assessment is definitive (due or below Nisab, not an
# estimate or a range). Saving starts the next Hawl on the day this one ended.
class Zakat::YearlyRecord
  BLOCKERS = %i[hawl_not_started hawl_not_complete prices_missing missing_information result_not_definitive].freeze

  attr_reader :profile, :today

  def initialize(profile, today: Date.current, dashboard: nil)
    @profile = profile
    @today = today
    @dashboard = dashboard
  end

  def dashboard
    @dashboard ||= Zakat::Dashboard.new(profile, date: today)
  end

  def blockers
    hawl = dashboard.hawl
    result = dashboard.result
    found = []
    found << :hawl_not_started unless hawl.started?
    found << :hawl_not_complete if hawl.started? && hawl.status != :due
    found << :prices_missing if result.prices.missing_metals.any?
    found << :missing_information if result.blocking_missing?
    # Hawl over, prices and answers present, but the history cannot settle
    # the amount (insufficient_history or requires_review): never saved as final.
    found << :result_not_definitive if found.empty? && (result.zakat_due.nil? || !result.definitive?)
    found
  end

  def saveable?
    blockers.empty?
  end

  def save!
    raise ArgumentError, "cannot save: #{blockers.join(', ')}" unless saveable?

    hawl = dashboard.hawl
    result = dashboard.result
    gold = result.prices.gold
    silver = result.prices.silver

    Zakat::Calculation.transaction do
      calculation = profile.calculations.create!(
        hawl_start_on: hawl.start_on,
        hawl_end_on: hawl.end_on,
        hijri_label: hawl.end_hijri.to_s,
        methodology: result.methodology,
        rules: result.rules,
        rulebook_version: result.rulebook_version,
        nisab_basis: result.nisab_basis,
        gold_price_per_gram: gold.per_gram,
        silver_price_per_gram: silver.per_gram,
        price_source: [ gold.source, silver.source ].uniq.one? ? gold.source.to_s : "mixed",
        prices_on: [ gold.date, silver.date ].compact.min || today,
        nisab_amount: result.nisab,
        total_assets: result.total_assets,
        total_deductions: result.total_deductions,
        net_wealth: result.net_wealth,
        rate: result.rate,
        zakat_due: result.zakat_due,
        currency: result.currency,
        breakdown: result.lines.map { |line| stored_line(line) },
        steps: [ prices_step(gold, silver), *result.steps ]
      )
      link_advance_payments(calculation)
      calculation
    end
  end

  private
    def stored_line(line)
      line.to_h.merge(rule: line.rule.to_s, reason: line.reason.to_s, side: line.side.to_s, source: line.source.to_s,
                      category: line.category.to_s, pool: line.pool&.to_s)
    end

    def prices_step(*prices)
      { key: "prices", prices: prices.to_h { |price| [ price.metal.to_s, { per_gram: price.per_gram.round(4), source: price.source.to_s, provider: price.provider, pair: price.pair, date: price.date&.iso8601 } ] } }
    end

    # Only when the member chose to count payments made before the Hawl ended
    # toward it (a question the rulebook does not cover).
    def link_advance_payments(calculation)
      return unless profile.scholar_choice(:advance_payments) == "count_toward_hawl"

      profile.payments.where(calculation_id: nil, currency: calculation.currency, paid_on: calculation.hawl_start_on..today)
             .update_all(calculation_id: calculation.id, updated_at: Time.current)
    end
end
