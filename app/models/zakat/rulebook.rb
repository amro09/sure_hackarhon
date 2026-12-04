# Reads config/zakat/rulebook.yml, the only source of Zakat rulings in the app.
# Nothing here decides a ruling: it returns what the file says for a
# methodology, and the references the file lists for it.
class Zakat::Rulebook
  PATH = Rails.root.join("config/zakat/rulebook.yml")

  Reference = Data.define(:key, :title, :publisher, :url)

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

  def position(key, preset)
    rule(key).fetch("positions").fetch(preset.to_s).to_s
  end

  # The schools that hold +value+ for a rule; empty for a contemporary option.
  def schools_holding(key, value)
    rule(key).fetch("positions").select { |_school, held| held.to_s == value.to_s }.keys
  end

  def contemporary?(key, value)
    Array(rule(key)["contemporary"]).map(&:to_s).include?(value.to_s)
  end

  # Every rule resolved for a methodology. A preset takes its own positions;
  # custom takes +base+'s positions, then any override the rulebook lists as
  # an option for that rule. Unknown rules and options are ignored.
  def resolve(methodology, overrides: {}, base: nil)
    preset = methodology.to_s == "custom" ? base.to_s : methodology.to_s
    raise ArgumentError, "unknown methodology #{methodology.inspect}" unless presets.include?(preset)

    rule_keys.index_with do |key|
      override = methodology.to_s == "custom" ? overrides.to_h.stringify_keys[key]&.to_s : nil
      override.present? && options_for(key).include?(override) ? override : position(key, preset)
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
