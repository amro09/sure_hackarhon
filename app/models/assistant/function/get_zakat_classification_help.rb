class Assistant::Function::GetZakatClassificationHelp < Assistant::Function
  include Assistant::Function::ZakatSupport

  MAX_RESULTS = 25

  class << self
    def name
      "get_zakat_classification_help"
    end

    def description
      <<~INSTRUCTIONS
        Help the user classify their wealth for Zakat. With a name, returns the user's matching
        accounts and hand-entered items; without one, returns every item still waiting for their
        input. Each item has its category, how it counts today and why, what is missing, the
        settings the user can change (what it is held for, include or exclude, their share) and the
        page to change them on.

        Ask the user the question the item needs (for example, what a property is held for)
        rather than assuming. Only the user can change a setting, on the page given; this tool
        changes nothing. Use get_zakat_rulings for the rule behind an item.

        #{Assistant::Function::ZakatSupport::GROUND_RULES}
      INSTRUCTIONS
    end
  end

  def strict_mode?
    false
  end

  def params_schema
    build_schema(
      required: [],
      properties: {
        name: { type: "string", description: "Part of an account's or item's name. Omit to list the items that need the user's input." }
      }
    )
  end

  def call(params = {})
    if (unavailable = zakat_unavailable_result)
      return unavailable
    end

    dashboard = Zakat::Dashboard.new(zakat_profile)
    collector = dashboard.collector
    lines = dashboard.result.lines.index_by(&:item_key)
    query = params["name"].to_s.strip.downcase

    items = if query.present?
      collector.items.select { |item| item.name.to_s.downcase.include?(query) }
    else
      collector.items.select { |item| collector.missing_for(item) }
    end

    {
      disclaimer: I18n.t("zakat.shared.disclaimer"),
      matched: items.size,
      items: items.first(MAX_RESULTS).map { |item| describe(item, lines[item.key], collector.missing_for(item)) },
      note: (query.present? && items.empty? ? "No account or item matches. Ask the user which one they mean, or to add it on #{routes.zakat_assets_path}." : nil)
    }.compact
  end

  private
    def describe(item, line, missing)
      {
        name: item.name,
        source: item.source.to_s,
        side: item.side.to_s,
        category: I18n.t("zakat.categories.#{item.category}", default: item.category.to_s.humanize),
        your_share: item.share&.to_f,
        held_for: item.intent && I18n.t("zakat.intents.#{item.intent}"),
        usage: item.usage && I18n.t("zakat.manual_assets.usages.#{item.usage}", default: item.usage.to_s.humanize),
        treatment: item.treatment && I18n.t("zakat.treatments.#{item.treatment}"),
        how_it_counts: line && zakat_line(line),
        related_rule: (line.rule.to_s if line && Zakat::Rulebook.current.rule?(line.rule)),
        missing: missing && zakat_missing(missing),
        can_change: changeable(item),
        change_on: change_path(item)
      }.compact
    end

    def changeable(item)
      if item.automatic?
        fields = [ "treatment (#{Zakat::AccountSetting::TREATMENTS.map { |t| I18n.t("zakat.treatments.#{t}") }.join(', ')})", "your share (%)" ]
        fields << "held for (#{Zakat::AccountSetting::INTENTS.map { |i| I18n.t("zakat.intents.#{i}") }.join(', ')})" if item.category.in?(Zakat::AssetCollector::INTENT_CATEGORIES)
        fields << "amount due within the coming year" if item.category == :long_term_debt
        fields
      else
        [ "every field of the entry, on its edit form" ]
      end
    end

    def change_path(item)
      if item.automatic?
        routes.edit_zakat_account_setting_path(item.account_id)
      else
        routes.edit_zakat_manual_asset_path(item.manual_asset_id)
      end
    end
end
