# One line of a Zakat breakdown: an asset or a debt, its full value, the part
# counted (or deducted), and what decided it. +rule+ names a rulebook rule or
# constant, or one of :user_choice, :scholar_choice and :app_default, so the
# page can say whether a line follows the rulebook or a choice. +reason+ is an
# i18n key under zakat.reasons, filled with +reason_params+.
Zakat::BreakdownLine = Data.define(
  :item_key, :source, :name, :category, :side, :value, :zakatable, :included,
  :rule, :reason, :reason_params, :pool, :approximation, :deferred, :deferred_kind
) do
  # +deferred+: under a separate Hawl, the end balance minus the lowest
  # balance (money younger than one year), labelled by +deferred_kind+:
  # :not_yet_due (Maliki), :advance_payment (Shafi'i, Hanbali: may be paid
  # early), or :advance_included (joined to the Hawl and counted; paying it
  # now is advance payment, as the Palestinian answer explains).
  def initialize(item_key:, source:, name:, category:, side:, value:, zakatable:, included:, rule:, reason:,
                 reason_params: {}, pool: nil, approximation: false, deferred: nil, deferred_kind: nil)
    super
  end

  def asset? = side == :asset
  def liability? = side == :liability

  def to_h
    super.merge(zakatable: zakatable&.to_s, value: value&.to_s, deferred: deferred&.to_s)
  end
end
