# A frozen yearly record of one Hawl's Zakat: the rules, rulebook version,
# prices and every breakdown line as they stood when the user saved it. Later
# changes to accounts, prices or settings never alter it.
class Zakat::Calculation < ApplicationRecord
  belongs_to :profile, class_name: "Zakat::Profile"
  has_many :payments, class_name: "Zakat::Payment", foreign_key: :calculation_id, dependent: :nullify, inverse_of: :calculation

  validates :hawl_start_on, :hawl_end_on, :hijri_label, :methodology, :rulebook_version, :nisab_basis,
            :gold_price_per_gram, :silver_price_per_gram, :price_source, :prices_on, :nisab_amount,
            :total_assets, :total_deductions, :net_wealth, :rate, :zakat_due, :currency, presence: true
  validates :hawl_end_on, uniqueness: { scope: :profile_id }
  validates :zakat_due, numericality: { greater_than_or_equal_to: 0 }
  validate :hawl_end_after_start

  scope :chronological, -> { order(:hawl_end_on) }
  scope :latest_first, -> { order(hawl_end_on: :desc) }

  def zakat_due_money = Money.new(zakat_due, currency)
  def nisab_money = Money.new(nisab_amount, currency)
  def total_assets_money = Money.new(total_assets, currency)
  def total_deductions_money = Money.new(total_deductions, currency)
  def net_wealth_money = Money.new(net_wealth, currency)

  # Payments linked to this calculation are stored in its currency.
  def paid_amount
    payments.sum(:amount)
  end

  def paid_money
    Money.new(paid_amount, currency)
  end

  def remaining_money
    Money.new([ zakat_due - paid_amount, 0 ].max, currency)
  end

  def fully_paid?
    zakat_due.positive? && paid_amount >= zakat_due
  end

  def previous
    profile.calculations.where(hawl_end_on: ...hawl_end_on).latest_first.first
  end

  CHOICE_RULES = %w[user_choice scholar_choice app_default].freeze

  # The breakdown lines as they were saved.
  def lines
    @lines ||= Array(breakdown).map do |line|
      line = line.to_h.symbolize_keys
      Zakat::BreakdownLine.new(
        item_key: line[:item_key], source: line[:source].to_s.to_sym, name: line[:name], category: line[:category].to_s.to_sym,
        side: line[:side].to_s.to_sym, value: line[:value] && BigDecimal(line[:value].to_s),
        zakatable: line[:zakatable] && BigDecimal(line[:zakatable].to_s), included: line[:included],
        rule: line[:rule].to_s.in?(CHOICE_RULES) ? line[:rule].to_sym : line[:rule].to_s,
        reason: line[:reason].to_s, reason_params: line[:reason_params].to_h, pool: line[:pool]&.to_sym,
        approximation: line[:approximation] == true
      )
    end
  end

  def asset_lines = lines.select(&:asset?)
  def liability_lines = lines.select(&:liability?)

  # The saved steps without the price snapshot, which #saved_prices reads.
  def calculation_steps
    Array(steps).reject { |step| step["key"] == "prices" }
  end

  def saved_prices
    Array(steps).find { |step| step["key"] == "prices" }&.dig("prices") || {}
  end

  private
    def hawl_end_after_start
      return unless hawl_start_on && hawl_end_on

      errors.add(:hawl_end_on, :after_start) unless hawl_end_on > hawl_start_on
    end
end
