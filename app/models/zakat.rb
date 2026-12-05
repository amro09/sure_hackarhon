# Smart Zakat: a per-user estimate of Zakat on the wealth a member owns, under
# the methodology they choose. Rulings come only from config/zakat/rulebook.yml
# (Zakat::Rulebook); see docs/llm-guides/zakat.md.
module Zakat
  def self.table_name_prefix
    "zakat_"
  end

  METHODOLOGY_PRESETS = %w[palestine hanafi maliki shafii hanbali].freeze
  METHODOLOGIES = (METHODOLOGY_PRESETS + %w[custom]).freeze
  NISAB_BASES = %w[gold silver].freeze
  TROY_OUNCE_GRAMS = BigDecimal("31.1034768")

  # Questions the rulebook does not cover. They are never coded as rulings:
  # the user picks an answer, labelled as theirs to settle with a scholar.
  SCHOLAR_CHOICES = {
    "minor_accounts" => %w[exclude include],
    "receivables_expected" => %w[include exclude],
    "receivables_doubtful" => %w[exclude include],
    "trade_goods_valuation" => %w[gold silver],
    "nisab_during_hawl" => %w[start_and_end whole_hawl],
    "advance_payments" => %w[separate count_toward_hawl]
  }.freeze

  # Questions rulebook v2 now answers (nisab_continuity, receivables). Saved answers stay
  # valid but are no longer asked or used where the rule applies.
  RETIRED_SCHOLAR_CHOICES = %w[nisab_during_hawl receivables_expected receivables_doubtful].freeze

  def self.open_scholar_choices
    SCHOLAR_CHOICES.except(*RETIRED_SCHOLAR_CHOICES)
  end

  # A rule's chosen option in words; "not chosen yet" when the methodology
  # holds no position and the member has not picked one.
  def self.rule_option_label(rule_key, option)
    return I18n.t("zakat.rules.not_chosen") if option.blank?

    I18n.t("zakat.rules.#{rule_key}.options.#{option}")
  end

  # What decided a breakdown line, in words: a rulebook rule or constant, the
  # member's own choice, or the app's default (never presented as a ruling).
  def self.rule_source_label(rule)
    case rule
    when :user_choice then I18n.t("zakat.rule_sources.user_choice")
    when :scholar_choice then I18n.t("zakat.rule_sources.scholar_choice")
    when :app_default then I18n.t("zakat.rule_sources.app_default")
    when :crypto_policy then I18n.t("zakat.rule_sources.crypto_policy", policy: Zakat::CryptoPolicy.policy_id)
    else
      if Zakat::Rulebook.current.rule?(rule)
        I18n.t("zakat.rule_sources.rule", title: I18n.t("zakat.rules.#{rule}.title"))
      else
        I18n.t("zakat.rule_sources.constant", title: I18n.t("zakat.constants.#{rule}"))
      end
    end
  end
end
