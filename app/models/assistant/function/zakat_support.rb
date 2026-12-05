# Shared plumbing for the Zakat tools. Zakat is preview-gated and per member:
# every tool reads only the calling user's own profile, and every figure comes
# from the same calculator and rulebook the Zakat pages use.
module Assistant::Function::ZakatSupport
  # Prepended to every Zakat tool description.
  GROUND_RULES = <<~RULES.freeze
    Ground rules for Zakat answers:
    - Never state a ruling, a school's position or a reference that the tools did not return.
      The rulebook (config/zakat/rulebook.yml) is the only source of rulings; cite its references
      by title and URL exactly as returned.
    - Separate general information (rulebook constants, the same in every school) from questions
      where the schools differ, and say which school holds which option.
    - Questions listed as not covered by the rulebook are the user's to settle with a scholar:
      describe the options, never pick one.
    - When information is missing, ask the user for it (or point them to the Zakat page that
      collects it) instead of guessing.
    - The app is not a fatwa and has no religious approval. Figures are estimates.
  RULES

  private
    def zakat_profile
      @zakat_profile ||= user.zakat_profile
    end

    def zakat_unavailable_result
      return nil if user.preview_features_enabled? && zakat_profile

      {
        error: "zakat_not_set_up",
        hint: "Do not retry. Tell the user to open Zakat in Sure and choose their methodology and Nisab basis first (#{routes.new_zakat_profile_path}).",
        disclaimer: I18n.t("zakat.shared.disclaimer")
      }
    end

    def routes
      Rails.application.routes.url_helpers
    end

    def zakat_amount(value)
      value&.to_d&.round(2)&.to_f
    end

    def zakat_rule_title(rule)
      Zakat::Rulebook.current.rule?(rule) ? I18n.t("zakat.rules.#{rule}.title") : nil
    end

    def zakat_line(line)
      {
        name: line.name,
        source: line.source.to_s,
        category: I18n.t("zakat.categories.#{line.category}", default: line.category.to_s.humanize),
        side: line.side.to_s,
        value: zakat_amount(line.value),
        counted: zakat_amount(line.zakatable),
        included: line.included,
        decided_by: Zakat.rule_source_label(line.rule),
        decided_by_type: zakat_decision_type(line.rule),
        reason: I18n.t("zakat.reasons.#{line.reason}", **line.reason_params.to_h.symbolize_keys),
        approximation: line.approximation
      }
    end

    def zakat_decision_type(rule)
      case rule
      when :user_choice then "member_choice"
      when :scholar_choice then "member_choice_not_covered_by_rulebook"
      when :app_default then "app_default_not_a_ruling"
      else Zakat::Rulebook.current.rule?(rule) ? "rulebook_rule" : "rulebook_constant"
      end
    end

    def zakat_missing(info)
      key = info.key == :price ? "price" : info.key
      { message: I18n.t("zakat.missing.keys.#{key}", name: info.name), blocking: info.blocking }
    end

    def zakat_references(references)
      references.map { |ref| { title: ref.title, publisher: ref.publisher, url: ref.link? ? ref.url : nil } }
    end
end
