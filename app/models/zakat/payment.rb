# A record of Zakat the user paid. Record only: the app moves no money. It can
# point at the yearly calculation it settles and at an existing transaction
# the user can see.
class Zakat::Payment < ApplicationRecord
  # The eight categories of Zakat recipients named in Qur'an 9:60.
  BENEFICIARY_CATEGORIES = %w[
    poor needy administrators reconciliation_of_hearts freeing_captives debtors cause_of_allah wayfarer
  ].freeze
  GIFTS_CATEGORY_KEY = "models.category.defaults.gifts_and_donations"

  belongs_to :profile, class_name: "Zakat::Profile"
  belongs_to :calculation, class_name: "Zakat::Calculation", optional: true, inverse_of: :payments
  belongs_to :linked_transaction, class_name: "Transaction", foreign_key: :transaction_id, optional: true

  validates :amount, numericality: { greater_than: 0 }
  validates :paid_on, :currency, presence: true
  validates :beneficiary, length: { maximum: 255 }
  validates :beneficiary_category, inclusion: { in: BENEFICIARY_CATEGORIES }, allow_nil: true
  validates :transaction_id, uniqueness: true, allow_nil: true
  validate :calculation_belongs_to_profile
  validate :currency_matches_calculation
  validate :transaction_visible_to_member

  before_validation :fill_from_transaction

  normalizes :beneficiary_category, with: ->(value) { value.presence }
  normalizes :currency, with: ->(value) { value.to_s.strip.upcase }

  scope :latest_first, -> { order(paid_on: :desc, created_at: :desc) }

  def amount_money
    Money.new(amount, currency)
  end

  # Transactions the member can see, newest first, those in a "Gifts &
  # donations" category first, to suggest as the payment's record.
  def self.transaction_candidates_for(profile, limit: 50)
    gift_names = LanguagesHelper::SUPPORTED_LOCALES.map { |locale| I18n.t(GIFTS_CATEGORY_KEY, locale: locale) }.uniq
    gift_ids = profile.family.categories.where(name: gift_names).or(profile.family.categories.where(lucide_icon: "hand-helping")).pluck(:id)
    scope = Transaction.joins(:entry)
                       .merge(Entry.where(account_id: profile.accessible_accounts.select(:id)))
                       .where.not(id: where.not(transaction_id: nil).select(:transaction_id))
                       .includes(:entry, :category)
    order_sql = if gift_ids.any?
      Arel.sql(sanitize_sql_array([ "CASE WHEN transactions.category_id IN (?) THEN 0 ELSE 1 END, entries.date DESC", gift_ids ]))
    else
      Arel.sql("entries.date DESC")
    end
    scope.order(order_sql).limit(limit)
  end

  private
    # A payment recorded from a transaction takes the amount, currency and
    # date the member left blank from it.
    def fill_from_transaction
      entry = linked_transaction&.entry
      return unless entry

      if amount.blank?
        self.amount = entry.amount.abs
        self.currency = entry.currency
      end
      self.paid_on ||= entry.date
    end

    def calculation_belongs_to_profile
      errors.add(:calculation, :invalid) if calculation && calculation.profile_id != profile_id
    end

    def currency_matches_calculation
      return unless calculation && currency.present?

      errors.add(:currency, :must_match_calculation, currency: calculation.currency) if calculation.currency != currency
    end

    def transaction_visible_to_member
      return if transaction_id.nil? || profile.nil?

      visible = Entry.where(entryable_type: "Transaction", entryable_id: transaction_id)
                     .where(account_id: profile.accessible_accounts.select(:id))
                     .exists?
      errors.add(:linked_transaction, :invalid) unless visible
    end
end
