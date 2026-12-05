class Assistant::Function::GetZakatRulings < Assistant::Function
  include Assistant::Function::ZakatSupport

  NOT_COVERED_TOPIC = "not_covered".freeze

  class << self
    def name
      "get_zakat_rulings"
    end

    def description
      <<~INSTRUCTIONS
        Look up what the app's Zakat rulebook says: its constants (Nisab of gold and silver, the
        rate, the Hawl), each rule with the option every school holds and the rulebook's note, the
        references for each, and the questions the rulebook does not cover.

        Quote only what this returns. "agreed" entries are general information; "differs" entries
        are questions where the schools differ: give each school's position and the user's applied
        option. If the user asks about something not in the result, say the rulebook does not
        cover it and suggest they ask a scholar; do not answer it from general knowledge as a
        ruling.

        #{Assistant::Function::ZakatSupport::GROUND_RULES}
      INSTRUCTIONS
    end
  end

  def strict_mode?
    false
  end

  def params_schema
    rulebook = Zakat::Rulebook.current
    build_schema(
      required: [],
      properties: {
        topic: {
          type: "string",
          enum: rulebook.constant_keys + rulebook.rule_keys + [ NOT_COVERED_TOPIC ],
          description: "One constant, one rule, or #{NOT_COVERED_TOPIC} for the questions the rulebook does not cover. Omit for everything."
        }
      }
    )
  end

  def call(params = {})
    return { error: "zakat_not_available", hint: "Do not retry. Zakat is a preview feature the user has not turned on." } unless user.preview_features_enabled?

    topic = params["topic"].presence
    if topic && !topic.in?(rulebook.constant_keys + rulebook.rule_keys + [ NOT_COVERED_TOPIC ])
      return { error: "unknown_topic", valid_topics: rulebook.constant_keys + rulebook.rule_keys + [ NOT_COVERED_TOPIC ] }
    end

    response = { disclaimer: I18n.t("zakat.shared.disclaimer"), rulebook_version: rulebook.version }
    response[:constants] = constants(topic) if topic.nil? || topic.in?(rulebook.constant_keys)
    response[:rules] = rules(topic) if topic.nil? || topic.in?(rulebook.rule_keys)
    response[:not_covered] = not_covered if topic.nil? || topic == NOT_COVERED_TOPIC
    response
  end

  private
    def rulebook
      Zakat::Rulebook.current
    end

    def applied_rules
      return {} unless zakat_profile

      @applied_rules ||= zakat_profile.resolved_rules
    end

    def constants(topic)
      keys = topic ? [ topic ] : rulebook.constant_keys
      keys.map do |key|
        constant = rulebook.constant(key)
        {
          key: key,
          title: I18n.t("zakat.constants.#{key}"),
          status: "agreed",
          value: constant["value"],
          rulebook_text: constant["summary"],
          references: zakat_references(rulebook.references_for_constant(key))
        }
      end
    end

    def rules(topic)
      keys = topic ? [ topic ] : rulebook.rule_keys
      keys.map do |key|
        positions = rulebook.presets.map { |preset| rulebook.position(key, preset) }
        status = if positions.include?(nil) then "user_must_choose_for_some_methodologies"
        elsif positions.uniq.one? then "agreed"
        else "differs"
        end
        {
          key: key,
          title: I18n.t("zakat.rules.#{key}.title"),
          status: status,
          options: rulebook.options_for(key).map do |option|
            {
              option: option,
              label: Zakat.rule_option_label(key, option),
              held_by: rulebook.schools_holding(key, option),
              contemporary_opinion: rulebook.contemporary?(key, option)
            }
          end,
          applied_for_you: applied_rules[key],
          rulebook_text: rulebook.rule(key)["note"],
          references: zakat_references(rulebook.references_for_rule(key))
        }
      end
    end

    def not_covered
      Zakat.open_scholar_choices.map do |key, options|
        {
          key: key,
          question: I18n.t("zakat.scholar_choices.#{key}.title"),
          status: I18n.t("zakat.shared.not_covered"),
          options: options.map { |option| I18n.t("zakat.scholar_choices.#{key}.options.#{option}") },
          your_choice: (choice = zakat_profile&.scholar_choice(key)) && I18n.t("zakat.scholar_choices.#{key}.options.#{choice}")
        }
      end
    end
end
