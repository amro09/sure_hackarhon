module ZakatHelper
  # Sections of the Zakat area, in the sub-navigation's order.
  def zakat_sections
    [
      { key: :dashboard, path: zakat_path },
      { key: :assets, path: zakat_assets_path },
      { key: :calculator, path: zakat_calculator_path },
      { key: :hawl, path: zakat_hawl_path },
      { key: :settings, path: edit_zakat_profile_path }
    ]
  end

  def zakat_section_active?(path)
    path == zakat_path ? current_page?(zakat_path) : request.path.start_with?(path)
  end

  # "Frankfurter · XAU/USD · 4 Dec 2026", "Your price · 1 Dec 2026", or "Missing".
  def zakat_price_source(price)
    case price.source
    when :live
      t("zakat.shared.price_source.live", provider: price.provider.to_s.titleize, pair: price.pair, date: zakat_date(price.date))
    when :manual
      t("zakat.shared.price_source.manual", date: zakat_date(price.date))
    when :simulation
      t("zakat.shared.price_source.simulation")
    else
      t("zakat.shared.price_source.missing")
    end
  end

  def zakat_date(date)
    date.present? ? format_date(date) : t("zakat.shared.no_date")
  end

  def zakat_hijri(date)
    Zakat::HijriDate.from_date(date).to_s
  end

  def zakat_methodology_label(profile)
    if profile.custom?
      t("zakat.methodologies.custom_based_on", base: t("zakat.methodologies.#{profile.custom_base_methodology}"))
    else
      t("zakat.methodologies.#{profile.methodology}")
    end
  end

  def zakat_rule_option_label(rule_key, option)
    t("zakat.rules.#{rule_key}.options.#{option}")
  end

  # Which schools hold an option, or "contemporary opinion" for one no school holds.
  def zakat_option_holders(rulebook, rule_key, option)
    schools = rulebook.schools_holding(rule_key, option)
    return t("zakat.rules.contemporary") if schools.empty? && rulebook.contemporary?(rule_key, option)

    schools.map { |school| t("zakat.methodologies.#{school}") }.to_sentence
  end

  def zakat_percent(ratio)
    number_to_percentage((ratio.to_d * 100), precision: 2, strip_insignificant_zeros: true)
  end

  # Intent matters for wealth whose purpose decides how it counts.
  def zakat_intent_applies?(account)
    Zakat::AssetCollector.category_for(account).in?(Zakat::AssetCollector::NEEDS_INTENT + %i[personal_property vehicle stocks crypto])
  end

  def zakat_treatment_label(item)
    parts = [ t("zakat.treatments.#{item.treatment}") ]
    parts << t("zakat.intents.#{item.intent}") if item.intent.present?
    parts.join(" · ")
  end

  # A manual item's value in the profile currency, or its weight when it is
  # valued from the day's metal price.
  def zakat_item_value(item)
    if item.by_weight?
      t("zakat.assets.by_weight", grams: number_with_precision(item.weight_grams, precision: 2, strip_insignificant_zeros: true))
    elsif item.value.nil?
      t("zakat.assets.unconvertible", currency: item.original.currency.iso_code)
    else
      format_money(Money.new(item.value, zakat_profile.currency))
    end
  end

  def zakat_reason(line)
    t("zakat.reasons.#{line.reason}", **line.reason_params.to_h.symbolize_keys)
  end

  # Where a line's treatment comes from: a rulebook rule or constant, the
  # member's own choice, or the app's default (never presented as a ruling).
  def zakat_rule_source(rule)
    rulebook = Zakat::Rulebook.current
    case rule
    when :user_choice then t("zakat.rule_sources.user_choice")
    when :scholar_choice then t("zakat.rule_sources.scholar_choice")
    when :app_default then t("zakat.rule_sources.app_default")
    else
      rulebook.rule?(rule) ? t("zakat.rule_sources.rule", title: t("zakat.rules.#{rule}.title")) : t("zakat.rule_sources.constant", title: t("zakat.constants.#{rule}"))
    end
  end

  def zakat_references_for(rule)
    rulebook = Zakat::Rulebook.current
    return [] unless rule.is_a?(String)

    rulebook.rule?(rule) ? rulebook.references_for_rule(rule) : rulebook.references_for_constant(rule)
  end

  def zakat_money(amount, currency = zakat_profile.currency)
    amount.nil? ? t("zakat.shared.unknown") : format_money(Money.new(amount, currency))
  end
end
