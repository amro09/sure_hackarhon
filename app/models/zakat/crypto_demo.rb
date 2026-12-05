# SYNTHETIC data for the crypto judge demo (docs/zakat/CRYPTO_JUDGE_DEMO.md),
# run by `bin/rails zakat:crypto_demo`. Every figure is synthetic: a gold
# price of 10,000 / 85 ILS per gram (so the gold Nisab is 10,000 ILS), cash
# of 7,000 ILS and 0.04 BTC at a synthetic 100,000 ILS. None of it is a
# market quote.
#
# It uses its own user and family, so no real member's data is touched, and
# replaces only that profile's entries each time it runs.
class Zakat::CryptoDemo
  EMAIL = "zakat-crypto-demo@example.com".freeze
  LABEL = "SYNTHETIC".freeze
  # Exact, passed to the engine as a price override so the Nisab is exactly
  # 10,000 ILS (a stored or live gold price would otherwise win). The profile
  # also keeps it as its manual price, rounded to the column's 4 decimals.
  SYNTHETIC_GOLD = BigDecimal(10_000) / 85
  GOLD_PER_GRAM = SYNTHETIC_GOLD.round(4)
  BTC_PRICE = BigDecimal(100_000)

  Scenario = Data.define(:name, :mode, :status, :zakat_due, :known_subtotal, :conditional_estimate, :nisab, :lines)

  attr_reader :date

  def initialize(email: EMAIL, date: Date.current)
    @email = email
    @date = date
  end

  def run
    profile = prepare_profile
    scenarios = []
    profile.update!(crypto_demo_mode: true)
    scenarios << scenario("1. Demo mode: cash 7,000 + 0.04 BTC", profile)
    profile.update!(crypto_demo_mode: false)
    scenarios << scenario("2. Production mode: same holdings", profile)
    profile.update!(crypto_demo_mode: true)
    add_nft(profile)
    scenarios << scenario("3. Demo mode + an NFT", profile)
    scenarios
  end

  def user
    @user ||= User.find_by(email: @email) || create_user
  end

  private
    def create_user
      family = Family.create!(name: "#{LABEL} crypto Zakat demo", currency: "ILS", locale: "en", country: "PS",
                              timezone: "Asia/Hebron", date_format: "%d-%m-%Y")
      family.users.create!(email: @email, first_name: "Synthetic", last_name: "Demo", role: "admin",
                           password: "Password1!", onboarded_at: Time.current,
                           preferences: { "preview_features_enabled" => true })
    end

    def prepare_profile
      profile = Zakat::Profile.find_by(user: user) || Zakat::Profile.build_for(user)
      profile.assign_attributes(
        currency: "ILS", methodology: "hanafi", nisab_basis: "gold", hawl_start_on: date - 360,
        manual_gold_price_per_gram: GOLD_PER_GRAM, manual_silver_price_per_gram: 1, manual_prices_on: date
      )
      profile.save!
      profile.manual_assets.destroy_all
      profile.manual_assets.create!(name: "#{LABEL} cash", kind: "cash", amount: 7_000, currency: "ILS")
      profile.manual_assets.create!(
        name: "#{LABEL} Bitcoin", kind: "crypto", currency: "ILS", asset_id: "bitcoin", holding_ref: "#{LABEL} wallet",
        asset_class: "currency_like", holding_type: "spot", quantity: BigDecimal("0.04"), owned_share: 1,
        access_status: "accessible", purpose: "savings", acquired_on: date - 400,
        unit_price: BTC_PRICE, price_currency: "ILS", priced_on: date, price_source: "#{LABEL} price, not a market quote"
      )
      profile
    end

    def add_nft(profile)
      profile.manual_assets.create!(
        name: "#{LABEL} NFT", kind: "crypto", currency: "ILS", asset_id: "#{LABEL.downcase}-nft", holding_ref: "#{LABEL} wallet",
        asset_class: "nft", holding_type: "spot", quantity: 1, owned_share: 1, access_status: "accessible",
        purpose: "unknown", acquired_on: date - 100
      )
    end

    # The Hawl began 360 days ago, so it is complete on +date+.
    def scenario(name, profile)
      profile.reload
      result = Zakat::Calculator.new(profile, date: date, hawl_start: profile.hawl_tracker.start_on,
                                              overrides: { prices: { gold: SYNTHETIC_GOLD, silver: 1 } }).result
      Scenario.new(
        name: name, mode: result.crypto_mode, status: result.status, zakat_due: result.zakat_due,
        known_subtotal: result.known_subtotal, conditional_estimate: result.conditional_estimate, nisab: result.nisab,
        lines: result.lines.map { |line| [ line.name, line.crypto&.fetch(:cz_code), line.crypto&.fetch(:state), line.zakatable ] }
      )
    end
end
