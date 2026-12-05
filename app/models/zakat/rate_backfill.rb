# Fetches the stored daily rates the Zakat Hawl scan needs, through the app's
# configured exchange-rate provider (ExchangeRate.import_provider_rates): gold
# and silver in each Zakat profile's currency, and each currency of the
# accounts those profiles count, into the profile currency.
#
# Without a configured provider (no TWELVE_DATA_API_KEY, for example) nothing
# is fetched and +blocked+ says so; the Hawl then shows the days as unknown
# rather than priced at today's rate. Zakat::RateImport loads files instead.
class Zakat::RateBackfill
  Pair = Data.define(:from, :to)
  Result = Data.define(:pairs, :synced, :blocked)

  def initialize(start_date:, end_date: Date.current, profiles: Zakat::Profile.all)
    @start_date = start_date
    @end_date = end_date
    @profiles = profiles
  end

  def pairs
    @pairs ||= @profiles.includes(:family).flat_map do |profile|
      target = profile.currency.to_s.upcase
      metals = Zakat::MetalPrices::METALS.values.map { |code| Pair.new(from: code, to: target) }
      currencies = profile.family.accounts.distinct.pluck(:currency).map(&:upcase) - [ target ]
      metals + currencies.map { |code| Pair.new(from: code, to: target) }
    end.uniq
  end

  def call
    if ExchangeRate.provider(ExchangeRate.provider_name).nil?
      return Result.new(pairs: pairs, synced: 0, blocked: :no_exchange_rate_provider_configured)
    end

    # The importer returns no count, so +synced+ is the number of stored rows
    # for these pairs and dates afterwards (the importer also writes carried-
    # forward rows for days the provider skips; see ZAKAT_REMAINING_BLOCKERS H-05).
    pairs.each do |pair|
      ExchangeRate.import_provider_rates(from: pair.from, to: pair.to, start_date: @start_date, end_date: @end_date)
    rescue StandardError => e
      Rails.error.report(e, context: { zakat_backfill: "#{pair.from}/#{pair.to}" })
    end
    Result.new(pairs: pairs, synced: stored_rows, blocked: nil)
  end

  private
    def stored_rows
      pairs.sum { |pair| ExchangeRate.where(from_currency: pair.from, to_currency: pair.to, date: @start_date..@end_date).count }
    end
end
