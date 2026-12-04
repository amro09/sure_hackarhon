# How one member treats one account for Zakat: whether to include it, what it
# is held for, the member's share of it, and (for loans) what falls due in the
# coming year.
#
# Shares: a member's explicit ownership_ratio is their share. Without one, the
# owner counts what other members have not claimed and a member the account is
# shared with counts nothing. Explicit shares on one account, across every
# profile in the family, never total more than 100%.
class Zakat::AccountSetting < ApplicationRecord
  TREATMENTS = %w[auto include exclude].freeze
  INTENTS = %w[personal_use trade trade_waiting rental investment].freeze

  belongs_to :profile, class_name: "Zakat::Profile"
  belongs_to :account

  validates :treatment, inclusion: { in: TREATMENTS }
  validates :intent, inclusion: { in: INTENTS }, allow_nil: true
  validates :ownership_ratio, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 1 }, allow_nil: true
  validates :due_within_year_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :currently_due_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :account_id, uniqueness: { scope: :profile_id }
  validate :account_accessible_to_member
  validate :shares_within_limit
  validate { errors.add(:ownership_ratio, :not_a_number) if @invalid_percent }

  normalizes :intent, with: ->(value) { value.presence }

  # Explicit shares other members of the family have claimed on +account+.
  def self.claimed_by_others(account, except_profile:)
    where(account_id: account.id)
      .where.not(profile_id: except_profile.id)
      .where.not(ownership_ratio: nil)
      .sum(:ownership_ratio)
  end

  # The share as a percentage, for the form.
  def ownership_percent
    ownership_ratio && (ownership_ratio * 100).round(2)
  end

  def ownership_percent=(value)
    self.ownership_ratio = value.blank? ? nil : (BigDecimal(value.to_s) / 100).round(4)
    @invalid_percent = false
  rescue ArgumentError
    @invalid_percent = true
  end

  def effective_ratio
    return ownership_ratio if ownership_ratio.present?
    return BigDecimal(0) unless account.owned_by?(profile.user)

    [ BigDecimal(1) - self.class.claimed_by_others(account, except_profile: profile), BigDecimal(0) ].max
  end

  private
    def account_accessible_to_member
      return unless account && profile

      unless profile.family.accounts.accessible_by(profile.user).exists?(id: account.id)
        errors.add(:account, :invalid)
      end
    end

    def shares_within_limit
      return if ownership_ratio.nil? || account.nil? || profile.nil?

      # Validations run inside save's transaction: locking the account row
      # serialises members claiming shares on the same account at once.
      Account.where(id: account.id).lock.pluck(:id)
      others = self.class.claimed_by_others(account, except_profile: profile)
      if others + ownership_ratio > 1
        errors.add(:ownership_ratio, :shares_exceed_total, available: ((1 - others) * 100).round(2).to_s("F"))
      end
    end
end
