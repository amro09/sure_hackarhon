# Gold and silver prices per gram in a currency, with where they came from.
#
# Live prices come from the exchange-rate lookup for XAU and XAG, which
# quotes one troy ounce, through Zakat::RateFallback (the configured provider,
# within the five-day window; no fallback provider quotes metals). When a metal has no live rate, the user's own
# price per gram (with its date) is used. A metal with neither is missing:
# it is never treated as a 1:1 rate, and a final calculation cannot be saved.
# A simulation can override either price; nothing here writes data except the
# rate cache the lookup itself keeps.
class Zakat::MetalPrices
  METALS = { gold: "XAU", silver: "XAG" }.freeze

  Price = Data.define(:metal, :per_gram, :source, :pair, :provider, :date) do
    def missing? = per_gram.nil?
    def live? = source == :live
    def manual? = source == :manual
    def simulated? = source == :simulation
  end

  attr_reader :currency, :date

  def initialize(currency:, date: Date.current, manual: {}, manual_on: nil, overrides: {}, lookup: true)
    @currency = currency.to_s.upcase
    @date = date
    @manual = manual.to_h.symbolize_keys
    @manual_on = manual_on
    @overrides = overrides.to_h.symbolize_keys
    @lookup = lookup
  end

  def self.for_profile(profile, date: Date.current, overrides: {}, lookup: true)
    new(
      currency: profile.currency,
      date: date,
      manual: { gold: profile.manual_gold_price_per_gram, silver: profile.manual_silver_price_per_gram },
      manual_on: profile.manual_prices_on,
      overrides: overrides,
      lookup: lookup
    )
  end

  def gold
    @gold ||= price_for(:gold)
  end

  def silver
    @silver ||= price_for(:silver)
  end

  def [](metal)
    metal.to_sym == :silver ? silver : gold
  end

  def complete?
    !gold.missing? && !silver.missing?
  end

  def missing_metals
    METALS.keys.select { |metal| self[metal].missing? }
  end

  private
    attr_reader :manual, :manual_on, :overrides

    def price_for(metal)
      pair = "#{METALS.fetch(metal)}/#{currency}"

      if (override = positive(overrides[metal]))
        return Price.new(metal: metal, per_gram: override, source: :simulation, pair: pair, provider: nil, date: date)
      end

      if (live = live_rate(metal))
        return Price.new(
          metal: metal,
          per_gram: (live.rate / Zakat::TROY_OUNCE_GRAMS).round(4),
          source: :live,
          pair: pair,
          provider: live.provider,
          date: live.date
        )
      end

      if (manual_price = positive(manual[metal]))
        return Price.new(metal: metal, per_gram: manual_price, source: :manual, pair: pair, provider: nil, date: manual_on)
      end

      Price.new(metal: metal, per_gram: nil, source: :missing, pair: pair, provider: nil, date: nil)
    end

    def live_rate(metal)
      return nil unless @lookup

      rates.find(from: METALS.fetch(metal), to: currency, date: date)
    rescue StandardError => e
      Rails.logger.warn("Zakat metal price lookup failed for #{metal}/#{currency}: #{e.class}")
      nil
    end

    def rates
      @rates ||= Zakat::RateFallback.new
    end

    def positive(value)
      return nil if value.blank?

      number = BigDecimal(value.to_s)
      number.positive? ? number : nil
    rescue ArgumentError
      nil
    end
end
