module ZakatHelper
  # Sections of the Zakat area, in the sub-navigation's order.
  def zakat_sections
    [
      { key: :dashboard, path: zakat_path },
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
end
