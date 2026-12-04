# Smart Zakat: a per-user estimate of Zakat on the wealth a member owns, under
# the methodology they choose. Rulings come only from config/zakat/rulebook.yml
# (Zakat::Rulebook); see docs/llm-guides/zakat.md.
module Zakat
  def self.table_name_prefix
    "zakat_"
  end

  METHODOLOGY_PRESETS = %w[hanafi maliki shafii hanbali].freeze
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
    "nisab_during_hawl" => %w[start_and_end whole_hawl]
  }.freeze
end
