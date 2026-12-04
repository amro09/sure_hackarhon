# One member's Zakat settings. Zakat is per user, by ownership: the profile
# belongs to a user, and every figure derived from it is scoped to the
# accounts that user can access.
class Zakat::Profile < ApplicationRecord
  belongs_to :family
  belongs_to :user

  has_many :account_settings, class_name: "Zakat::AccountSetting", dependent: :destroy
  has_many :manual_assets, class_name: "Zakat::ManualAsset", dependent: :destroy
  has_many :calculations, class_name: "Zakat::Calculation", dependent: :destroy
  has_many :payments, class_name: "Zakat::Payment", dependent: :destroy

  validates :methodology, inclusion: { in: Zakat::METHODOLOGIES }
  validates :custom_base_methodology, inclusion: { in: Zakat::METHODOLOGY_PRESETS }, if: :custom?
  validates :nisab_basis, inclusion: { in: Zakat::NISAB_BASES }
  validates :currency, presence: true
  validates :reminder_days_before, numericality: { only_integer: true, in: 0..60 }
  validates :manual_gold_price_per_gram, :manual_silver_price_per_gram,
            numericality: { greater_than: 0 }, allow_nil: true
  validates :manual_prices_on, presence: true, if: -> { manual_gold_price_per_gram.present? || manual_silver_price_per_gram.present? }
  validates :user_id, uniqueness: true
  validate :currency_is_known
  validate :user_in_family
  validate :overrides_listed_in_rulebook
  validate :scholar_choices_known

  before_validation :clear_custom_fields_for_presets
  before_validation :normalize_currency
  before_validation :clear_manual_prices_on_currency_change

  def self.build_for(user)
    new(user: user, family: user.family, currency: user.family.currency)
  end

  def custom?
    methodology == "custom"
  end

  def rulebook
    Zakat::Rulebook.current
  end

  def resolved_rules
    rulebook.resolve(methodology, overrides: rule_overrides, base: custom_base_methodology)
  end

  # Rules the methodology holds no position on and the member has not chosen.
  def unchosen_rules
    resolved_rules.select { |_key, option| option.nil? }.keys
  end

  def scholar_choice(key)
    value = scholar_choices.to_h[key.to_s]
    Zakat::SCHOLAR_CHOICES.fetch(key.to_s).include?(value) ? value : nil
  end

  def metal_prices(date: Date.current, overrides: {}, lookup: true)
    Zakat::MetalPrices.for_profile(self, date: date, overrides: overrides, lookup: lookup)
  end

  def hawl_tracker(today: Date.current)
    Zakat::HawlTracker.new(self, today: today)
  end

  def accessible_accounts
    family.accounts.accessible_by(user)
  end

  def setting_for(account)
    account_settings.detect { |setting| setting.account_id == account.id } ||
      account_settings.build(account: account)
  end

  def regenerate_calendar_feed_token!
    update!(calendar_feed_token: SecureRandom.urlsafe_base64(24))
  end

  def revoke_calendar_feed_token!
    update!(calendar_feed_token: nil)
  end

  private
    def clear_custom_fields_for_presets
      return if custom?

      self.custom_base_methodology = nil
      # A preset keeps only the member's choices on rules it holds no
      # position on; everything else comes from the preset.
      self.rule_overrides = rule_overrides.to_h.select do |key, _value|
        rulebook.rule?(key) && !rulebook.positioned?(key, methodology)
      end
    end

    def normalize_currency
      self.currency = currency.to_s.strip.upcase.presence
    end

    # Manual prices are in the profile's currency; after a currency change
    # they would be read in the wrong one, so they go unless re-entered.
    def clear_manual_prices_on_currency_change
      return unless persisted? && currency_changed?
      return if manual_gold_price_per_gram_changed? || manual_silver_price_per_gram_changed?

      self.manual_gold_price_per_gram = nil
      self.manual_silver_price_per_gram = nil
      self.manual_prices_on = nil
    end

    def currency_is_known
      return if currency.blank?

      Money::Currency.new(currency)
    rescue Money::Currency::UnknownCurrencyError
      errors.add(:currency, :inclusion)
    end

    def user_in_family
      errors.add(:user, :invalid) if user && family && user.family_id != family_id
    end

    def overrides_listed_in_rulebook
      return if rule_overrides.blank?

      rule_overrides.each do |key, value|
        unless rulebook.rule?(key) && rulebook.options_for(key).include?(value.to_s)
          errors.add(:rule_overrides, :invalid)
          break
        end
      end
    end

    def scholar_choices_known
      scholar_choices.to_h.each do |key, value|
        unless Zakat::SCHOLAR_CHOICES.key?(key) && Zakat::SCHOLAR_CHOICES[key].include?(value)
          errors.add(:scholar_choices, :invalid)
          break
        end
      end
    end
end
