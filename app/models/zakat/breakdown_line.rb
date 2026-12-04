# One line of a Zakat breakdown: an asset or a debt, its full value, the part
# counted (or deducted), and what decided it. +rule+ names a rulebook rule or
# constant, or one of :user_choice, :scholar_choice and :app_default, so the
# page can say whether a line follows the rulebook or a choice. +reason+ is an
# i18n key under zakat.reasons, filled with +reason_params+.
Zakat::BreakdownLine = Data.define(
  :item_key, :source, :name, :category, :side, :value, :zakatable, :included,
  :rule, :reason, :reason_params, :pool, :approximation
) do
  def initialize(item_key:, source:, name:, category:, side:, value:, zakatable:, included:, rule:, reason:,
                 reason_params: {}, pool: nil, approximation: false)
    super
  end

  def asset? = side == :asset
  def liability? = side == :liability

  def to_h
    super.merge(zakatable: zakatable&.to_s, value: value&.to_s)
  end
end
