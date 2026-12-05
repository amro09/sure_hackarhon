# Exchange rates for the Zakat code only (metal prices and currency
# conversions), with a fallback provider when the configured one leaves the
# rate stale. The rest of Sure keeps using ExchangeRate as it is; nothing here
# changes the configured provider or how ExchangeRate picks it.
#
# Order: the configured provider, through ExchangeRate.find_or_fetch_rate
# (the stored rate of the day or the last five days, else the provider), as
# before. If that leaves no rate, or one FALLBACK_AFTER old or older, each
# fallback provider is asked once, with a short timeout; its answer is used
# only when it is newer and inside ExchangeRate's five-day window. A missing
# rate is nil, never 1.
#
# Fallback providers are keyless and quote the pair according to their own
# code and tests. Frankfurter quotes ordinary currency pairs but not XAU or
# XAG. Yahoo Finance also quotes currency pairs, but its client retries up to
# five times with ten-second timeouts, so it is not asked while a page
# renders. No provider here quotes XAU or XAG, so metals have no fallback:
# Zakat::MetalPrices goes on to the member's own price, else missing.
class Zakat::RateFallback
  FALLBACK_AFTER = 2.days

  FALLBACKS = {
    "frankfurter" => -> { Provider::Frankfurter.new(timeout: 3, max_retries: 0) }
  }.freeze

  # Pairs with these codes on either side are never asked of a fallback.
  NO_FALLBACK_CODES = Zakat::MetalPrices::METALS.values.freeze

  # A provider that could not be reached is skipped for this long, so one
  # page does not wait on it once per conversion.
  DOWN_FOR = 1.minute
  # A pair the fallbacks had nothing newer for is not asked again for this long.
  CHECKED_FOR = 1.hour

  # rate: per one unit of +from+; provider: the provider's registry name, nil
  # for the same currency; fallback: whether a fallback provider gave it.
  Rate = Data.define(:from, :to, :rate, :date, :provider, :fallback)

  def initialize
    @memo = {}
  end

  # The rate from +from+ into +to+ for +date+, or nil when there is none.
  def find(from:, to:, date: Date.current)
    from = from.to_s.upcase
    to = to.to_s.upcase
    return Rate.new(from: from, to: to, rate: BigDecimal(1), date: date, provider: nil, fallback: false) if from == to

    key = [ from, to, date ]
    return @memo[key] if @memo.key?(key)

    @memo[key] = lookup(from, to, date)
  end

  private
    def lookup(from, to, date)
      primary = primary_rate(from, to, date)
      return primary if primary && fresh?(primary, date)
      return primary unless fallback_allowed?(from, to)

      fallback = fallback_rate(from, to, date, newer_than: primary&.date)
      fallback || primary
    end

    # As the rest of Sure gets it: find_or_fetch_rate only returns a stored
    # rate from the five-day window, else what the provider answers now.
    def primary_rate(from, to, date)
      rate = ExchangeRate.find_or_fetch_rate(from: from, to: to, date: date)
      return nil unless rate && ExchangeRate.valid_rate?(rate.rate)

      Rate.new(from: from, to: to, rate: BigDecimal(rate.rate.to_s), date: rate.date, provider: ExchangeRate.provider_name, fallback: false)
    rescue StandardError => e
      Rails.logger.warn("Zakat rate lookup failed for #{from}/#{to}: #{e.class}")
      nil
    end

    def fallback_allowed?(from, to)
      (NO_FALLBACK_CODES & [ from, to ]).empty? && fallback_names.any?
    end

    # The configured provider is never its own fallback.
    def fallback_names
      FALLBACKS.keys - [ ExchangeRate.provider_name.to_s ]
    end

    def fallback_rate(from, to, date, newer_than:)
      fallback_names.each do |name|
        next if Rails.cache.read(down_key(name)) || Rails.cache.read(checked_key(name, from, to, date))

        rate = fetch_from(name, from, to, date)
        if rate && live?(rate.date, date) && (newer_than.nil? || rate.date > newer_than)
          store(name, rate)
          return Rate.new(from: from, to: to, rate: BigDecimal(rate.rate.to_s), date: rate.date, provider: name, fallback: true)
        end

        Rails.cache.write(checked_key(name, from, to, date), true, expires_in: CHECKED_FOR)
      end
      nil
    end

    def fetch_from(name, from, to, date)
      response = FALLBACKS.fetch(name).call.fetch_exchange_rate(from: from, to: to, date: date)
      if response.success?
        rate = response.data
        return rate if rate && ExchangeRate.valid_rate?(rate.rate)

        return nil
      end

      error = response.error
      Rails.cache.write(down_key(name), true, expires_in: DOWN_FOR) if error.respond_to?(:failure_code) && error.failure_code == :unreachable
      Rails.logger.warn("Zakat fallback rate from #{name} failed for #{from}/#{to}: #{error.class}")
      nil
    rescue StandardError => e
      Rails.logger.warn("Zakat fallback rate from #{name} failed for #{from}/#{to}: #{e.class}")
      nil
    end

    # Stored as ExchangeRate.find_or_fetch_rate stores a provider's answer:
    # the row is created once (another process may win the race), an unusable
    # row is replaced, and the balances a new rate feeds are refreshed.
    def store(name, rate)
      stored = begin
        ExchangeRate.find_or_create_by!(from_currency: rate.from, to_currency: rate.to, date: rate.date) do |exchange_rate|
          exchange_rate.rate = rate.rate
        end
      rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
        return ExchangeRate.find_by(from_currency: rate.from, to_currency: rate.to, date: rate.date)
      end

      if stored.rate.to_d.positive?
        return stored unless stored.previously_new_record?
      else
        stored.update!(rate: rate.rate)
      end

      ExchangeRate::BalanceRefresh.enqueue(
        [ { from: stored.from_currency, to: stored.to_currency, date: stored.date, stored_at: stored.created_at } ],
        source: self.class.name, provider: name
      )
      stored
    rescue ActiveRecord::ActiveRecordError => e
      Rails.logger.warn("Zakat could not store the #{name} rate #{rate.from}/#{rate.to} on #{rate.date}: #{e.class}")
      nil
    end

    def fresh?(rate, date)
      rate.date > date - FALLBACK_AFTER
    end

    def live?(rate_date, date)
      rate_date.present? && rate_date >= date - ExchangeRate::Provided::NEAREST_RATE_LOOKBACK_DAYS
    end

    def down_key(name)
      "zakat:rate_fallback:#{name}:down"
    end

    def checked_key(name, from, to, date)
      "zakat:rate_fallback:#{name}:checked:#{from}:#{to}:#{date}"
    end
end
