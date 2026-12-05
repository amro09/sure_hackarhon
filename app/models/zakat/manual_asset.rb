# Wealth or debt the user enters by hand: anything not tracked as an account
# (gold kept at home, money owed to them, business stock, a debt to a friend).
class Zakat::ManualAsset < ApplicationRecord
  ASSET_KINDS = %w[cash gold silver stocks investment business_inventory commercial_real_estate receivable other_asset].freeze
  LIABILITY_KINDS = %w[short_term_debt long_term_debt].freeze
  KINDS = (ASSET_KINDS + LIABILITY_KINDS).freeze
  # Crypto holdings are entered in the Digital assets section, with their own
  # fields (Zakat::CryptoClassifier), not in the general manual-asset form.
  CRYPTO_KIND = "crypto".freeze
  ALL_KINDS = (KINDS + [ CRYPTO_KIND ]).freeze
  CRYPTO_FIELDS = %i[asset_id holding_ref asset_class holding_type quantity unit_price price_currency price_source
                     priced_on purpose access_status owned_share policy_id].freeze
  METAL_KINDS = %w[gold silver].freeze
  USAGES = %w[investment personal_jewelry trade trade_waiting].freeze
  COLLECTABILITIES = %w[expected doubtful dead].freeze
  # Manual kinds that count only once the member says what they are held for.
  NEEDS_USAGE = %w[commercial_real_estate other_asset].freeze
  # The kinds each optional field applies to. The form shows a field only for
  # these kinds, and a value left over from another kind is cleared.
  FIELD_KINDS = {
    weight_grams: METAL_KINDS,
    purity: METAL_KINDS,
    usage: METAL_KINDS + %w[business_inventory commercial_real_estate other_asset],
    collectability: %w[receivable],
    due_within_year_amount: %w[long_term_debt],
    currently_due_amount: LIABILITY_KINDS,
    acquired_on: %w[cash gold silver stocks investment crypto],
    **CRYPTO_FIELDS.index_with { [ CRYPTO_KIND ] }
  }.freeze

  belongs_to :profile, class_name: "Zakat::Profile"

  # Form-only: an asset id typed when "Other" is chosen in the crypto form.
  attr_accessor :other_asset_id

  validates :name, presence: true, length: { maximum: 255 }
  validates :kind, inclusion: { in: ALL_KINDS }
  validates :currency, presence: true
  validates :amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :amount, presence: true, unless: -> { metal? || crypto? }
  with_options if: :crypto? do
    validates :asset_id, :holding_ref, presence: true, length: { maximum: 100 }
    validates :quantity, presence: true, numericality: { greater_than_or_equal_to: 0 }
    validates :asset_class, inclusion: { in: Zakat::CryptoPolicy::ASSET_CLASSES }
    validates :holding_type, inclusion: { in: Zakat::CryptoPolicy::HOLDING_TYPES }
    validates :purpose, inclusion: { in: Zakat::CryptoPolicy::PURPOSES }, allow_nil: true
    validates :access_status, inclusion: { in: Zakat::CryptoPolicy::ACCESS_STATUSES }, allow_nil: true
    validates :unit_price, numericality: { greater_than: 0 }, allow_nil: true
    validates :owned_share, numericality: { greater_than: 0, less_than_or_equal_to: 1 }, allow_nil: true
    validates :asset_id, uniqueness: { scope: %i[profile_id holding_ref], conditions: -> { where(kind: CRYPTO_KIND) } }
    validate :price_currency_is_known
  end
  validates :weight_grams, numericality: { greater_than: 0 }, allow_nil: true
  validates :purity, numericality: { greater_than: 0, less_than_or_equal_to: 1 }, allow_nil: true
  validates :usage, inclusion: { in: USAGES }, allow_nil: true
  validates :collectability, inclusion: { in: COLLECTABILITIES }, allow_nil: true
  validates :due_within_year_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :currently_due_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :metal_has_amount_or_weight
  validate :personal_jewelry_only_for_metals
  validate :currency_is_known

  normalizes :usage, :collectability, with: ->(value) { value.presence }
  before_validation :clear_fields_for_other_kinds
  normalizes :currency, with: ->(value) { value.to_s.strip.upcase }
  normalizes :price_currency, with: ->(value) { value.to_s.strip.upcase.presence }
  normalizes :asset_id, with: ->(value) { value.to_s.strip.downcase.presence }
  normalizes :holding_ref, :price_source, :purpose, :access_status, with: ->(value) { value.to_s.strip.presence }
  before_validation :set_crypto_policy

  scope :assets, -> { where(kind: ASSET_KINDS) }
  scope :crypto, -> { where(kind: CRYPTO_KIND) }
  scope :liabilities, -> { where(kind: LIABILITY_KINDS) }
  scope :ordered, -> { order(:kind, :name) }

  def liability?
    kind.in?(LIABILITY_KINDS)
  end

  def metal?
    kind.in?(METAL_KINDS)
  end

  def crypto?
    kind == CRYPTO_KIND
  end

  # The form asks for ownership as a percentage; it is stored as a share
  # (0..1). Left blank, the share stays unconfirmed (NEEDS_DATA).
  def ownership_percent
    owned_share && (owned_share * 100).to_s("F").sub(/\.0\z/, "")
  end

  def ownership_percent=(value)
    self.owned_share = value.blank? ? nil : BigDecimal(value.to_s) / 100
  rescue ArgumentError
    self.owned_share = -1 # rejected by the owned_share validation
  end

  def crypto_classification(date:)
    Zakat::CryptoClassifier.new(self, date: date).call
  end

  def amount_money
    amount.nil? ? nil : Money.new(amount, currency)
  end

  def self.field_applies?(field, kind)
    FIELD_KINDS.fetch(field.to_sym).include?(kind.to_s)
  end

  private
    def clear_fields_for_other_kinds
      FIELD_KINDS.each do |field, kinds|
        self[field] = nil unless kinds.include?(kind)
      end
    end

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

    def price_currency_is_known
      return if price_currency.blank?

      Money::Currency.new(price_currency)
    rescue Money::Currency::UnknownCurrencyError
      errors.add(:price_currency, :inclusion)
    end

    def set_crypto_policy
      self.policy_id = Zakat::CryptoPolicy.policy_id if crypto?
    end
end
