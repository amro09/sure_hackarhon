# Turns the member's accessible accounts and their manual entries into Zakat
# items, in the profile's currency and scaled by the member's share.
#
# It describes each item (what kind of wealth it is, its value, what the user
# said about it); it never decides whether an item is Zakatable. That is
# Zakat::Calculator's job, under the resolved rules. A value that cannot be
# converted (Zakat::RateFallback finds no rate) is left unknown (nil) and
# listed as missing, never counted at 1:1.
class Zakat::AssetCollector
  GOLD_INVESTMENT_SUBTYPES = %w[gold gold_etf gold_mf sgb].freeze
  RETIREMENT_SUBTYPES = %w[
    401k roth_401k 403b 457b tsp ira roth_ira sep_ira simple_ira lisa sipp workplace_pension_uk
    rrsp dpsp prpp lira rrif lif lrif prif rlif super smsf pillar_3a riester nps apy epf ppf pension retirement
  ].freeze
  RESTRICTED_SUBTYPES = %w[hsa rdsp].freeze
  # Accounts held for a child: whether they count is a question the rulebook
  # does not cover, so the member answers it (Zakat::SCHOLAR_CHOICES).
  MINOR_SUBTYPES = %w[529_plan ugma utma resp ssy].freeze
  PERSONAL_PROPERTY_SUBTYPES = %w[single_family_home multi_family_home condominium townhouse apartment second_home].freeze
  BUSINESS_PROPERTY_SUBTYPES = %w[commercial investment_property plot agri_land].freeze
  # Categories that count only once the member says what they are held for.
  NEEDS_INTENT = %i[business_property property other_account_asset].freeze
  # Categories whose purpose (personal use, trade, rental, investment) changes how they count.
  INTENT_CATEGORIES = (NEEDS_INTENT + %i[personal_property vehicle stocks crypto]).freeze

  Item = Struct.new(
    :key, :source, :name, :category, :side, :value, :original, :share,
    :weight_grams, :purity, :usage, :intent, :treatment, :collectability,
    :due_within_year, :due_within_year_source, :currently_due, :currently_due_suggestion, :currently_due_suggestion_source,
    :acquired_on, :hawl_floor, :hawl_floor_source,
    :account_id, :manual_asset_id, :accountable_type, :subtype,
    :crypto, :crypto_price,
    keyword_init: true
  ) do
    # +crypto+: the holding's Zakat::CryptoClassifier::Classification, set
    # only while crypto handling is enabled (Zakat::CryptoPolicy.enabled?).
    def crypto? = !crypto.nil?
    def asset? = side == :asset
    def liability? = side == :liability
    def automatic? = source == :automatic
    def manual? = source == :manual
    # A metal entered by weight alone is valued by the calculator from the
    # day's price, so a nil value there is not unknown.
    def by_weight? = original.nil? && weight_grams.present?
    def known? = !value.nil? || by_weight?
  end

  MissingInfo = Data.define(:key, :item_key, :name, :blocking)

  # A suggested figure for what is due now on a debt account, in the
  # account's currency, with where it came from; nil when there is none.
  # Only ever shown as a suggestion: the member confirms the amount.
  def self.currently_due_suggestion(account, date: Date.current)
    case account.accountable_type
    when "Loan"
      payment = account.accountable.monthly_payment
      [ [ payment.amount, countable_balance(account) ].min, :loan_instalment ] if payment&.amount&.positive?
    when "CreditCard"
      statement = card_statement_balance(account, date)
      if statement then [ statement, :card_statement ]
      elsif countable_balance(account).positive? then [ countable_balance(account), :card_balance ]
      end
    end
  end

  def self.card_statement_balance(account, date)
    close_day = account.accountable.try(:statement_close_day)
    return if close_day.nil?

    month = date.day >= close_day ? date : date.prev_month
    closed_on = Date.new(month.year, month.month, [ close_day, month.end_of_month.day ].min)
    balance = account.balances.where(currency: account.currency, date: ..closed_on).order(date: :desc).limit(1).pick(:end_balance)&.to_d
    balance if balance&.positive?
  end

  # The balance that counts, in the account's currency. Sure stores what is
  # owed on a liability as a positive balance, so a negative balance is an
  # overdraft on an asset or a credit on a liability: neither is wealth to
  # count nor a debt to deduct, so it counts as zero.
  def self.countable_balance(account)
    [ account.balance.to_d, BigDecimal(0) ].max
  end

  def self.category_for(account)
    subtype = account.subtype.to_s

    case account.accountable_type
    when "Depository"
      RESTRICTED_SUBTYPES.include?(subtype) ? :restricted : :cash
    when "Investment"
      if GOLD_INVESTMENT_SUBTYPES.include?(subtype) then :gold_investment
      elsif RETIREMENT_SUBTYPES.include?(subtype) then :retirement
      elsif RESTRICTED_SUBTYPES.include?(subtype) then :restricted
      elsif MINOR_SUBTYPES.include?(subtype) then :minor_account
      else :stocks
      end
    when "Crypto" then :crypto
    when "Property"
      if PERSONAL_PROPERTY_SUBTYPES.include?(subtype) then :personal_property
      elsif BUSINESS_PROPERTY_SUBTYPES.include?(subtype) then :business_property
      else :property
      end
    when "Vehicle" then :vehicle
    when "OtherAsset" then :other_account_asset
    when "CreditCard", "OtherLiability" then :short_term_debt
    when "Loan" then :long_term_debt
    else :other_account_asset
    end
  end

  attr_reader :profile, :date, :hawl_start

  def initialize(profile, date: Date.current, hawl_start: nil)
    @profile = profile
    @date = date
    @hawl_start = hawl_start
  end

  def items
    @items ||= account_items + manual_items
  end

  def assets
    items.select(&:asset?)
  end

  def liabilities
    items.select(&:liability?)
  end

  # Facts the member still has to supply, whatever the methodology: values
  # that could not be converted, accounts that need a classification or a
  # confirmation, and questions the rulebook leaves to them. The calculator
  # adds the ones that depend on the rules (prices, debts due this year).
  # +rules+: the resolved rules being applied (the profile's by default; the
  # simulator passes each school's).
  def missing(rules: profile.resolved_rules)
    items.filter_map { |item| missing_for(item, rules: rules) }
  end

  def missing_for(item, rules: profile.resolved_rules)
    rules = rules.to_h.stringify_keys
    # Crypto holdings report their own state (NEEDS_DATA, REQUIRES_REVIEW)
    # on their line; they never block the rest of the assessment here.
    return nil if item.crypto?

    key = if item.share.to_d.zero? then nil
    elsif !item.known? then :conversion
    elsif item.treatment != "auto" then nil
    elsif item.category.in?(NEEDS_INTENT) && item.intent.blank? then :classification
    elsif item.category.in?(%i[retirement restricted]) && rules["restricted_funds"].nil? then :confirm_restricted
    elsif item.category == :minor_account && profile.scholar_choice(:minor_accounts).nil? then :scholar_choice
    elsif item.manual? && Zakat::ManualAsset::NEEDS_USAGE.include?(item.category.to_s) && item.usage.nil? then :classification
    elsif item.category == :receivable && item.collectability.nil? then :collectability
    elsif item.category == :receivable && item.collectability == "expected" && rules["receivables"].nil? &&
          profile.scholar_choice(:receivables_expected).nil? then :receivable_choice
    elsif item.by_weight? && item.purity.nil? then :purity
    elsif item.intent.in?(%w[rental investment]) && item.category.in?(NEEDS_INTENT + %i[personal_property vehicle]) then :inclusion_choice
    end
    key && MissingInfo.new(key: key, item_key: item.key, name: item.name, blocking: key != :purity)
  end

  def accounts
    @accounts ||= profile.accessible_accounts.visible.includes(:accountable).alphabetically.to_a
  end

  # The rates this collector converts with, shared so other conversions in
  # the same request agree with it.
  def rates
    @rates ||= Zakat::RateFallback.new
  end

  # Account items split into the member's own accounts and those shared with them.
  def owned_and_shared_items
    owned_ids = accounts.select { |account| account.owned_by?(profile.user) }.map(&:id).to_set
    items.select(&:automatic?).partition { |item| owned_ids.include?(item.account_id) }
  end

  private
    def currency
      profile.currency
    end

    def settings_by_account
      @settings_by_account ||= profile.account_settings.where(account_id: accounts.map(&:id)).index_by(&:account_id)
    end

    def claimed_by_others
      @claimed_by_others ||= Zakat::AccountSetting
        .where(account_id: accounts.map(&:id))
        .where.not(profile_id: profile.id)
        .where.not(ownership_ratio: nil)
        .group(:account_id)
        .sum(:ownership_ratio)
    end

    def share_for(account, setting)
      return setting.ownership_ratio if setting&.ownership_ratio.present?
      return BigDecimal(0) unless account.owned_by?(profile.user)

      [ BigDecimal(1) - claimed_by_others.fetch(account.id, 0).to_d, BigDecimal(0) ].max
    end

    def account_items
      accounts.map do |account|
        setting = settings_by_account[account.id]
        share = share_for(account, setting)
        balance = self.class.countable_balance(account)
        native = Money.new(balance * share, account.currency)

        item = Item.new(
          key: "account:#{account.id}",
          source: :automatic,
          name: account.name,
          category: category_for(account),
          side: account.classification == "liability" ? :liability : :asset,
          value: convert(native),
          original: Money.new(balance, account.currency),
          share: share,
          intent: setting&.intent,
          treatment: setting&.treatment || "auto",
          account_id: account.id,
          accountable_type: account.accountable_type,
          subtype: account.subtype
        )
        add_due_within_year(item, account, setting, share) if account.accountable_type == "Loan"
        add_currently_due(item, account, setting) if item.liability?
        add_hawl_floor(item, account, share) if item.category == :cash
        item.crypto = Zakat::CryptoClassifier.account if item.category == :crypto && Zakat::CryptoPolicy.enabled?
        item
      end
    end

    def manual_items
      assets = profile.manual_assets.ordered.to_a
      assets.reject!(&:crypto?) unless Zakat::CryptoPolicy.enabled?

      assets.map do |asset|
        next crypto_item(asset) if asset.crypto?

        Item.new(
          key: "manual:#{asset.id}",
          source: :manual,
          name: asset.name,
          category: asset.kind.to_sym,
          side: asset.liability? ? :liability : :asset,
          value: asset.amount.nil? ? nil : convert(Money.new(asset.amount, asset.currency)),
          original: asset.amount_money,
          share: BigDecimal(1),
          weight_grams: asset.weight_grams,
          purity: asset.purity,
          usage: asset.usage,
          treatment: "auto",
          collectability: asset.collectability,
          due_within_year: asset.due_within_year_amount && convert(Money.new(asset.due_within_year_amount, asset.currency)),
          due_within_year_source: asset.due_within_year_amount ? :user : nil,
          currently_due: asset.currently_due_amount && convert(Money.new(asset.currently_due_amount, asset.currency)),
          acquired_on: asset.acquired_on,
          manual_asset_id: asset.id
        )
      end
    end

    # A crypto holding: quantity × owned share × unit price, converted with
    # the dated rate of the valuation day. Exact decimals; nothing is rounded
    # before aggregation. Unknown (nil) unless every input is there.
    def crypto_item(asset)
      classification = asset.crypto_classification(date: date)
      native = if asset.quantity && asset.owned_share && asset.unit_price && asset.price_currency.present?
        asset.quantity.to_d * asset.owned_share.to_d * asset.unit_price.to_d
      end

      Item.new(
        key: "manual:#{asset.id}",
        source: :manual,
        name: asset.name,
        category: :crypto,
        side: :asset,
        value: native && classification.state != :needs_data ? convert(Money.new(native, asset.price_currency)) : nil,
        original: native && Money.new(native, asset.price_currency),
        share: asset.owned_share || BigDecimal(1),
        usage: asset.purpose,
        treatment: "auto",
        acquired_on: asset.acquired_on,
        manual_asset_id: asset.id,
        crypto: classification,
        crypto_price: {
          asset_id: asset.asset_id, quantity: asset.quantity, unit_price: asset.unit_price,
          price_currency: asset.price_currency, priced_on: asset.priced_on, price_source: asset.price_source
        }
      )
    end

    def category_for(account)
      self.class.category_for(account)
    end

    # What falls due on a loan in the coming year: the member's own figure,
    # else twelve scheduled payments capped at the balance, else unknown.
    def add_due_within_year(item, account, setting, share)
      if setting&.due_within_year_amount.present?
        item.due_within_year = convert(Money.new(setting.due_within_year_amount, account.currency))
        item.due_within_year_source = :user
      elsif (payment = account.accountable.monthly_payment) && payment.amount.positive?
        yearly = [ payment.amount * 12, self.class.countable_balance(account) ].min * share
        item.due_within_year = convert(Money.new(yearly, account.currency))
        item.due_within_year_source = :schedule
      end
    end

    # What is already due and unpaid on a debt, only as the member confirms
    # it. A suggestion is shown beside the field but never used on its own:
    # a loan's current instalment, or a card's balance at its last statement
    # (its current balance when no statement day or balance row exists).
    def add_currently_due(item, account, setting)
      if setting&.currently_due_amount.present?
        item.currently_due = convert(Money.new(setting.currently_due_amount, account.currency))
      end

      suggestion, source = self.class.currently_due_suggestion(account, date: date)
      return if suggestion.nil?

      item.currently_due_suggestion = Money.new(suggestion, account.currency)
      item.currently_due_suggestion_source = source
    end

    # The lowest balance a cash account held since the Hawl began, scaled by
    # share: an approximation of the money that was held for the whole Hawl,
    # used when money acquired during the Hawl starts its own Hawl.
    def add_hawl_floor(item, account, share)
      return if hawl_start.nil? || hawl_start > date

      rows = account.balances.where(currency: account.currency)
      opening = rows.where(date: ..hawl_start).order(date: :desc).limit(1).pick(:end_balance)
      lowest_in_window = rows.where(date: hawl_start..date).minimum(:end_balance)
      candidates = [ opening, lowest_in_window, account.balance ].compact.map(&:to_d)
      return if opening.nil? && lowest_in_window.nil?

      item.hawl_floor = convert(Money.new([ candidates.min, BigDecimal(0) ].max * share, account.currency))
      item.hawl_floor_source = :balances
    end

    # nil when there is no rate (see Zakat::RateFallback), never 1:1.
    def convert(money)
      return nil if money.nil?

      rate = rates.find(from: money.currency.iso_code, to: currency, date: date)
      rate && money.amount.to_d * rate.rate
    end
end
