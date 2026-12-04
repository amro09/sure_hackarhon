# Wealth or debt the user enters by hand: anything not tracked as an account
# (gold kept at home, money owed to them, business stock, a debt to a friend).
class Zakat::ManualAsset < ApplicationRecord
  ASSET_KINDS = %w[cash gold silver stocks investment business_inventory commercial_real_estate receivable other_asset].freeze
  LIABILITY_KINDS = %w[short_term_debt long_term_debt].freeze
  KINDS = (ASSET_KINDS + LIABILITY_KINDS).freeze
  METAL_KINDS = %w[gold silver].freeze
  USAGES = %w[investment personal_jewelry trade trade_waiting].freeze
  COLLECTABILITIES = %w[expected doubtful].freeze

  belongs_to :profile, class_name: "Zakat::Profile"

  validates :name, presence: true, length: { maximum: 255 }
  validates :kind, inclusion: { in: KINDS }
  validates :currency, presence: true
  validates :amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :amount, presence: true, unless: :metal?
  validates :weight_grams, numericality: { greater_than: 0 }, allow_nil: true
  validates :purity, numericality: { greater_than: 0, less_than_or_equal_to: 1 }, allow_nil: true
  validates :usage, inclusion: { in: USAGES }, allow_nil: true
  validates :collectability, inclusion: { in: COLLECTABILITIES }, allow_nil: true
  validates :due_within_year_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :metal_has_amount_or_weight
  validate :personal_jewelry_only_for_metals
  validate :currency_is_known

  normalizes :usage, :collectability, with: ->(value) { value.presence }
  normalizes :currency, with: ->(value) { value.to_s.strip.upcase }

  scope :assets, -> { where(kind: ASSET_KINDS) }
  scope :liabilities, -> { where(kind: LIABILITY_KINDS) }
  scope :ordered, -> { order(:kind, :name) }

  def liability?
    kind.in?(LIABILITY_KINDS)
  end

  def metal?
    kind.in?(METAL_KINDS)
  end

  def amount_money
    amount.nil? ? nil : Money.new(amount, currency)
  end

  private
    def metal_has_amount_or_weight
      return unless metal?

      errors.add(:weight_grams, :blank) if amount.nil? && weight_grams.nil?
    end

    def personal_jewelry_only_for_metals
      errors.add(:usage, :inclusion) if usage == "personal_jewelry" && !metal?
    end

    def currency_is_known
      return if currency.blank?

      Money::Currency.new(currency)
    rescue Money::Currency::UnknownCurrencyError
      errors.add(:currency, :inclusion)
    end
end
