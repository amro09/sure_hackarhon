module ZakatHelper
  # Sections of the Zakat area, in the sub-navigation's order.
  def zakat_sections
    [
      { key: :dashboard, path: zakat_path },
      { key: :assets, path: zakat_assets_path },
      { key: :calculator, path: zakat_calculator_path },
      { key: :hawl, path: zakat_hawl_path },
      { key: :payments, path: zakat_payments_path },
      { key: :history, path: zakat_calculations_path },
      { key: :simulation, path: zakat_simulation_path },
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

  # A price snapshot saved with a yearly record, as a Price for display.
  def zakat_saved_price(metal, snapshot)
    snapshot = snapshot.to_h
    Zakat::MetalPrices::Price.new(
      metal: metal.to_sym, per_gram: snapshot["per_gram"] && BigDecimal(snapshot["per_gram"].to_s), source: snapshot["source"].to_s.to_sym,
      pair: snapshot["pair"], provider: snapshot["provider"], date: snapshot["date"].presence && Date.iso8601(snapshot["date"])
    )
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
    Zakat.rule_option_label(rule_key, option)
  end

  # Which schools hold an option, or "contemporary opinion" for one no school holds.
  def zakat_option_holders(rulebook, rule_key, option)
    return t("zakat.rules.your_choice_needed") if option.blank?

    schools = rulebook.schools_holding(rule_key, option)
    return t("zakat.rules.contemporary") if schools.empty? && rulebook.contemporary?(rule_key, option)

    schools.map { |school| t("zakat.methodologies.#{school}") }.to_sentence
  end

  def zakat_percent(ratio)
    number_to_percentage((ratio.to_d * 100), precision: 2, strip_insignificant_zeros: true)
  end

  # Intent matters for wealth whose purpose decides how it counts.
  def zakat_intent_applies?(account)
    Zakat::AssetCollector.category_for(account).in?(Zakat::AssetCollector::INTENT_CATEGORIES)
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

  # The chat entry shows only when the member's assistant can run.
  def zakat_assistant_available?
    Current.user.ai_enabled? && ai_feature_available?(:chat)
  end

  REMINDER_VARIANTS = { due_soon: :info, hawl_complete: :warning, nisab_reached: :info, nisab_fell: :warning, missing_info: :warning, unpaid: :warning }.freeze

  # A reminder's title or body, with its date in the reader's locale.
  def zakat_reminder_text(alert, part)
    params = alert.params.to_h.symbolize_keys.except(:hawl_started)
    params[:date] = I18n.l(params[:date], format: :long) if params[:date]
    t("zakat.reminders.#{alert.kind}.#{part}", **params)
  end

  def zakat_reminder_variant(alert)
    REMINDER_VARIANTS.fetch(alert.kind, :info)
  end

  PAYMENT_STATUS_TONES = { paid: :success, partly_paid: :warning, unpaid: :warning }.freeze

  def zakat_payment_status(calculation)
    return :paid if calculation.fully_paid? || calculation.zakat_due.zero?

    calculation.paid_amount.positive? ? :partly_paid : :unpaid
  end

  # A signed difference, or "unknown" when either side is.
  def zakat_change(amount, currency)
    return t("zakat.shared.unknown") if amount.nil?

    "#{'+' if amount.positive?}#{zakat_money(amount, currency)}"
  end

  def zakat_rule_source(rule)
    Zakat.rule_source_label(rule)
  end

  def zakat_references_for(rule)
    rulebook = Zakat::Rulebook.current
    return [] unless rule.is_a?(String)

    rulebook.rule?(rule) ? rulebook.references_for_rule(rule) : rulebook.references_for_constant(rule)
  end

  # Settings fields that live in the "Advanced settings" section.
  ZAKAT_ADVANCED_SETTINGS = %i[
    custom_base_methodology rule_overrides manual_gold_price_per_gram manual_silver_price_per_gram manual_prices_on
    scholar_choices reminder_days_before notify_due notify_missing_info notify_nisab_changes notify_unpaid
  ].freeze

  # The advanced section opens by itself when the member needs it: a custom
  # methodology, an error on one of its fields, or a metal with no price.
  def zakat_advanced_settings_open?(profile, prices)
    profile.custom? ||
      ZAKAT_ADVANCED_SETTINGS.any? { |attribute| profile.errors.include?(attribute) } ||
      prices&.missing_metals&.any? || false
  end

  # The presets that hold a position on a rule, for the settings form's
  # "rules left to you" section to hide it under them.
  def zakat_presets_positioned(rulebook, rule_key)
    rulebook.presets.select { |preset| rulebook.positioned?(rule_key, preset) }
  end

  def zakat_money(amount, currency = zakat_profile.currency)
    amount.nil? ? t("zakat.shared.unknown") : format_money(Money.new(amount, currency))
  end
end
