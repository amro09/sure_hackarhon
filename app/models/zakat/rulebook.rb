# Reads config/zakat/rulebook.yml, the only source of Zakat rulings in the app.
# Nothing here decides a ruling: it returns what the file says for a
# methodology, and the references the file lists for it.
class Zakat::Rulebook
  PATH = Rails.root.join("config/zakat/rulebook.yml")

  Reference = Data.define(:key, :title, :publisher, :url) do
    # Only a web address is linked; a reference without one is shown as text.
    def link? = url.to_s.match?(%r{\Ahttps?://}i)
  end

  class << self
    def current
      @current = nil if Rails.env.development?
      @current ||= new(YAML.safe_load_file(PATH))
    end
  end

  def initialize(data)
    @data = data.deep_stringify_keys.freeze
  end

  def version
    data.fetch("version")
  end

  def rate
    BigDecimal(data.dig("constants", "rate", "value").to_s)
  end

  def gold_nisab_grams
    BigDecimal(data.dig("constants", "gold_nisab_grams", "value").to_s)
  end

  def silver_nisab_grams
    BigDecimal(data.dig("constants", "silver_nisab_grams", "value").to_s)
  end

  def nisab_grams(basis)
    basis.to_s == "silver" ? silver_nisab_grams : gold_nisab_grams
  end

  def constant(key)
    data.fetch("constants").fetch(key.to_s)
  end

  def constant_keys
    data.fetch("constants").keys
  end

  def methodologies
    data.fetch("methodologies")
  end

  def presets
    methodologies - %w[custom]
  end

  def rule_keys
    data.fetch("rules").keys
  end

  def rule(key)
    data.fetch("rules").fetch(key.to_s)
  end

  def rule?(key)
    data.fetch("rules").key?(key.to_s)
  end

  def options_for(key)
    rule(key).fetch("options").map(&:to_s)
  end

  # The option a methodology holds for a rule, or nil when the rulebook lists
  # none for it (no classical text): the user must choose, never a default.
  def position(key, preset)
    rule(key).fetch("positions")[preset.to_s]&.to_s
  end

  def positioned?(key, preset)
    position(key, preset).present?
  end

  # Rules a methodology holds no position on, so the user has to choose them.
  def unpositioned_rule_keys(preset)
    rule_keys.reject { |key| positioned?(key, preset) }
  end

  # Rules at least one preset holds no position on.
  def user_choice_rule_keys
    rule_keys.select { |key| presets.any? { |preset| !positioned?(key, preset) } }
  end

  def methodology_note(methodology)
    data.fetch("methodology_notes", {})[methodology.to_s]
  end

  def references_for_methodology(methodology)
    references(methodology_note(methodology)&.fetch("references", []))
  end

  # The schools that hold +value+ for a rule; empty for a contemporary option.
  def schools_holding(key, value)
    return [] if value.nil?

    rule(key).fetch("positions").select { |_school, held| held.to_s == value.to_s }.keys
  end

  def contemporary?(key, value)
    Array(rule(key)["contemporary"]).map(&:to_s).include?(value.to_s)
  end

  # Every rule resolved for a methodology. A preset takes its own positions;
  # custom takes +base+'s positions, then any override the rulebook lists as
  # an option for that rule. Where the methodology holds no position, the
  # user's own choice applies under any methodology; with no choice the rule
  # resolves to nil (missing information). Unknown rules and options are ignored.
  def resolve(methodology, overrides: {}, base: nil)
    custom = methodology.to_s == "custom"
    preset = custom ? base.to_s : methodology.to_s
    raise ArgumentError, "unknown methodology #{methodology.inspect}" unless presets.include?(preset)

    chosen = overrides.to_h.stringify_keys
    rule_keys.index_with do |key|
      held = position(key, preset)
      override = chosen[key]&.to_s
      usable = override.present? && options_for(key).include?(override) && (custom || held.nil?)
      usable ? override : held
    end
  end

  def references_for_rule(key)
    references(rule(key).fetch("references"))
  end

  def references_for_constant(key)
    references(constant(key).fetch("references"))
  end

  def references(keys)
    Array(keys).map do |ref_key|
      ref = data.fetch("references").fetch(ref_key.to_s)
      Reference.new(key: ref_key.to_s, title: ref["title"], publisher: ref["publisher"], url: ref["url"])
    end
  end

  def all_references
    references(data.fetch("references").keys)
  end

  private
    attr_reader :data
end
