class Assistant::Function::GetZakatSummary < Assistant::Function
  include Assistant::Function::ZakatSupport

  class << self
    def name
      "get_zakat_summary"
    end

    def description
      <<~INSTRUCTIONS
        Get the user's own Zakat estimate as the Zakat pages show it: methodology, the rule each
        question resolves to, Hawl dates (Hijri and Gregorian), gold and silver prices with their
        source, Nisab, every asset and debt line with the amount counted and what decided it, the
        totals, the estimate, and the information still missing.

        decided_by_type says whether a line follows a rulebook rule or constant, the member's own
        choice, a choice on a question the rulebook does not cover, or an app default that is not
        a ruling. When missing_information has blocking entries, the estimate is incomplete: ask
        the user for those items. zakat_due is null when it cannot be computed (for example a
        missing metal price); never fill it in yourself. Use get_zakat_rulings for the rulebook
        text and references behind a rule.

        #{Assistant::Function::ZakatSupport::GROUND_RULES}
      INSTRUCTIONS
    end
  end

  def strict_mode?
    false
  end

  def params_schema
    build_schema(properties: {}, required: [])
  end

  def call(_params = {})
    if (unavailable = zakat_unavailable_result)
      return unavailable
    end

    dashboard = Zakat::Dashboard.new(zakat_profile)
    result = dashboard.result
    hawl = dashboard.hawl
    rulebook = zakat_profile.rulebook

    {
      disclaimer: I18n.t("zakat.shared.disclaimer"),
      currency: result.currency,
      date: result.date.iso8601,
      methodology: I18n.t("zakat.methodologies.#{zakat_profile.methodology}"),
      custom_base: (I18n.t("zakat.methodologies.#{zakat_profile.custom_base_methodology}") if zakat_profile.custom?),
      rulebook_version: result.rulebook_version,
      rules: result.rules.to_h do |key, option|
        [ key, { title: zakat_rule_title(key), applied: Zakat.rule_option_label(key, option), held_by: rulebook.schools_holding(key, option), contemporary: rulebook.contemporary?(key, option) } ]
      end,
      nisab_basis: I18n.t("zakat.nisab_bases.#{result.nisab_basis}"),
      hawl: {
        status: hawl.status.to_s,
        start_on: hawl.start_on&.iso8601,
        start_hijri: hawl.start_hijri&.to_s,
        due_on: hawl.end_on&.iso8601,
        due_hijri: hawl.end_hijri&.to_s,
        days_left: hawl.days_left
      },
      prices: %w[gold silver].index_with { |metal| price_info(result.prices[metal]) },
      nisab: zakat_amount(result.nisab),
      total_assets: zakat_amount(result.total_assets),
      total_deductions: zakat_amount(result.total_deductions),
      net_wealth: zakat_amount(result.net_wealth),
      above_nisab: result.above_nisab,
      rate: result.rate.to_f,
      zakat_due: zakat_amount(result.zakat_due),
      status: result.status,
      projected_zakat_due_if_hawl_completes: zakat_amount(result.projected_zakat_due),
      hawl_continuity: result.continuity&.to_h,
      complete: result.complete?,
      assets: result.asset_lines.map { |line| zakat_line(line) },
      debts: result.liability_lines.map { |line| zakat_line(line) },
      missing_information: result.missing.map { |info| zakat_missing(info) },
      pages: {
        dashboard: routes.zakat_path,
        assets: routes.zakat_assets_path,
        calculation: routes.zakat_calculator_path,
        settings: routes.edit_zakat_profile_path
      }
    }
  end

  private
    def price_info(price)
      return { missing: true } if price.missing?

      { per_gram: price.per_gram.to_f, source: price.source.to_s, provider: price.provider, date: price.date&.iso8601 }
    end
end
