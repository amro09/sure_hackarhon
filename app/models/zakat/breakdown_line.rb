# One line of a Zakat breakdown: an asset or a debt, its full value, the part
# counted (or deducted), and what decided it. +rule+ names a rulebook rule or
# constant, or one of :user_choice, :scholar_choice and :app_default, so the
# page can say whether a line follows the rulebook or a choice. +reason+ is an
# i18n key under zakat.reasons, filled with +reason_params+.
Zakat::BreakdownLine = Data.define(
  :item_key, :source, :name, :category, :side, :value, :zakatable, :included,
  :rule, :reason, :reason_params, :pool, :approximation, :deferred, :deferred_kind, :nisab_amount, :zakatable_lower
) do
  # +nisab_amount+: what the line adds toward Nisab (by default what it
  # counts; under a separate Hawl, money younger than a year still counts
  # toward Nisab though not toward the amount). +zakatable_lower+: when the
  # counted part cannot be pinned down (which money was spent first is not
  # recorded), its lower bound; +zakatable+ is then the upper bound.
  # +deferred+: under a separate Hawl, the end balance minus the lowest
  # balance (money younger than one year), labelled by +deferred_kind+:
  # :not_yet_due (Maliki), :advance_payment (Shafi'i, Hanbali: may be paid
  # early), or :advance_included (joined to the Hawl and counted; paying it
  # now is advance payment, as the Palestinian answer explains).
  def initialize(item_key:, source:, name:, category:, side:, value:, zakatable:, included:, rule:, reason:,
                 reason_params: {}, pool: nil, approximation: false, deferred: nil, deferred_kind: nil,
                 nisab_amount: nil, zakatable_lower: nil)
    super(item_key:, source:, name:, category:, side:, value:, zakatable:, included:, rule:, reason:, reason_params:, pool:,
          approximation:, deferred:, deferred_kind:, nisab_amount: nisab_amount || zakatable, zakatable_lower: zakatable_lower || zakatable)
  end

  def bounded? = zakatable_lower != zakatable

  def asset? = side == :asset
  def liability? = side == :liability

  def to_h
    super.merge(zakatable: zakatable&.to_s, value: value&.to_s, deferred: deferred&.to_s,
                nisab_amount: nisab_amount&.to_s, zakatable_lower: zakatable_lower&.to_s)
  end
end
