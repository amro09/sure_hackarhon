# Synthetic, dated price observations for Zakat tests. The Hawl scan reads a
# Nisab only from observations dated on or before each day (never today's
# price for past days), so tests that check a Hawl day by day store a daily
# series, as a market-data import would.
module ZakatTestHelper
  ZAKAT_TEST_OUNCE = BigDecimal("31.1034768")

  # One row per day from +from+ to +to+ for FROM/TO; +per_gram+ is the price
  # of a gram (metals are stored per troy ounce), +rate+ a plain rate.
  def store_daily_rates(from:, to: "USD", start_on:, end_on:, per_gram: nil, rate: nil)
    value = per_gram ? BigDecimal(per_gram.to_s) * ZAKAT_TEST_OUNCE : BigDecimal(rate.to_s)
    now = Time.current
    rows = (start_on..end_on).map do |day|
      { from_currency: from, to_currency: to, date: day, rate: value, created_at: now, updated_at: now }
    end
    ExchangeRate.upsert_all(rows, unique_by: %i[from_currency to_currency date]) if rows.any?
  end

  # Gold 100 and silver 1 per gram, every day of the range (the research
  # addendum's synthetic prices: gold Nisab 8,500, silver Nisab 595).
  def store_synthetic_metal_prices(start_on:, end_on:, gold: 100, silver: 1, currency: "USD")
    store_daily_rates(from: "XAU", to: currency, start_on: start_on, end_on: end_on, per_gram: gold)
    store_daily_rates(from: "XAG", to: currency, start_on: start_on, end_on: end_on, per_gram: silver)
  end
end
