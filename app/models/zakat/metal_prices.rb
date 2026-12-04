# Gold and silver prices per gram in a currency for one date, with where they
# came from and the date of the observation used.
#
# Order: a simulation override; the exchange-rate lookup for XAU/XAG (which
# quotes one troy ounce) when it returns an observation on or before the date
# and within the staleness limit; the stored rates read through
# Zakat::RateHistory (direct, inverse, or through USD); the member's own price
# per gram, only for dates on or after the day it was entered and within
# MANUAL_MAX_AGE_DAYS of it. Otherwise the metal is missing: never 1:1, never
# a price from a later date, never a value rounded before it is used. A stale
# observation is reported as :stale (missing), not used.
class Zakat::MetalPrices
  METALS = { gold: "XAU", silver: "XAG" }.freeze
  DEFAULT_MANUAL_MAX_AGE_DAYS = 31

  # +date+: the observation date the price rests on; +requested_on+: the date asked for.
  Price = Data.define(:metal, :per_gram, :source, :pair, :provider, :date, :requested_on) do
    def initialize(metal:, per_gram:, source:, pair:, provider:, date:, requested_on: nil)
      super
    end

    def missing? = per_gram.nil?
    def live? = source == :live
    def stored? = source == :stored
    def manual? = source == :manual
    def simulated? = source == :simulation
    def stale? = source == :stale
    def age_days = date && requested_on && (requested_on - date).to_i
  end

  def self.manual_max_age_days
    value = ENV["ZAKAT_MANUAL_PRICE_MAX_AGE_DAYS"].to_s
    value.match?(/\A\d+\z/) ? value.to_i : DEFAULT_MANUAL_MAX_AGE_DAYS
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
      build = ->(per_gram, source, provider, observed_on) {
        Price.new(metal: metal, per_gram: per_gram, source: source, pair: pair, provider: provider, date: observed_on, requested_on: date)
      }

      if (override = positive(overrides[metal]))
        return build.call(override, :simulation, nil, date)
      end

      stale_on = nil
      if (live = live_rate(metal))
        return build.call(BigDecimal(live.rate.to_s) / Zakat::TROY_OUNCE_GRAMS, :live, ExchangeRate.provider_name, live.date) if usable_date?(live.date)

        stale_on = live.date if live.date <= date
      end

      if @lookup && (stored = stored_rate(metal))
        return build.call(stored.rate / Zakat::TROY_OUNCE_GRAMS, :stored, stored.via.to_s, stored.observed_on)
      end

      if (manual_price = positive(manual[metal])) && manual_applies?
        return build.call(manual_price, :manual, nil, manual_on)
      end

      return build.call(nil, :stale, ExchangeRate.provider_name, stale_on) if stale_on

      build.call(nil, :missing, nil, nil)
    end

    # On or before the requested date (never a later observation) and within the limit.
    def usable_date?(observed_on)
      observed_on.present? && observed_on <= date && (date - observed_on).to_i <= Zakat::RateHistory.max_age_days
    end

    # A manual price holds from the day it was entered, for a limited time; it
    # is never applied to dates before it was entered.
    def manual_applies?
      manual_on.present? && manual_on <= date && (date - manual_on).to_i <= self.class.manual_max_age_days
    end

    def live_rate(metal)
      return nil unless @lookup

      rate = ExchangeRate.find_or_fetch_rate(from: METALS.fetch(metal), to: currency, date: date)
      rate if rate && ExchangeRate.valid_rate?(rate.rate) && rate.respond_to?(:date) && rate.date
    rescue StandardError => e
      Rails.logger.warn("Zakat metal price lookup failed for #{metal}/#{currency}: #{e.class}")
      nil
    end

    def stored_rate(metal)
      Zakat::RateHistory.new(from: METALS.fetch(metal), to: currency, through: date).on(date)
    rescue StandardError => e
      Rails.logger.warn("Zakat stored metal price lookup failed for #{metal}/#{currency}: #{e.class}")
      nil
    end

    def positive(value)
      return nil if value.blank?

      number = BigDecimal(value.to_s)
      number.positive? ? number : nil
    rescue ArgumentError
      nil
    end
end
