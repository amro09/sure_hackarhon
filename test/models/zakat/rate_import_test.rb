require "test_helper"

class Zakat::RateImportTest < ActiveSupport::TestCase
  setup do
    ExchangeRate.where(from_currency: %w[XAU USD]).delete_all
  end

  test "imports per-gram metal prices as troy-ounce rates and rejects bad rows" do
    rows = [ [ "2025-01-02", "85.5" ], [ "2025-01-03", "86" ], [ "not a date", "1" ], [ "2025-01-04", "-1" ], [ "2099-01-01", "90" ] ]
    result = Zakat::RateImport.new(from: "XAU", to: "USD", unit: :per_gram, rows: rows, today: Date.new(2026, 12, 5)).call

    assert_equal 2, result.inserted
    assert_equal %i[bad_date bad_value future_date], result.rejected.map { |row| row[:reason] }
    stored = ExchangeRate.find_by(from_currency: "XAU", to_currency: "USD", date: Date.new(2025, 1, 2))
    assert_equal BigDecimal("85.5") * Zakat::TROY_OUNCE_GRAMS, stored.rate
    assert_nil ExchangeRate.find_by(from_currency: "XAU", date: Date.new(2025, 1, 4)), "nothing is interpolated or fixed up"
  end

  test "re-importing a date replaces it and says so" do
    Zakat::RateImport.new(from: "USD", to: "ILS", unit: :rate, rows: [ [ "2025-01-02", "3.65" ] ]).call
    result = Zakat::RateImport.new(from: "USD", to: "ILS", unit: :rate, rows: [ [ "2025-01-02", "3.66" ], [ "2025-01-03", "3.67" ] ]).call

    assert_equal [ 1, 1 ], [ result.inserted, result.replaced ]
    assert_equal BigDecimal("3.66"), ExchangeRate.find_by(from_currency: "USD", to_currency: "ILS", date: Date.new(2025, 1, 2)).rate
  end

  test "imported rows are what the Hawl scan reads, as of each day" do
    Zakat::RateImport.new(from: "XAU", to: "USD", unit: :per_ounce, rows: [ [ "2025-01-02", "2669.0" ] ]).call
    history = Zakat::RateHistory.new(from: "XAU", to: "USD", through: Date.new(2025, 1, 31))

    assert_equal BigDecimal("2669.0"), history.on(Date.new(2025, 1, 5)).rate
    assert_nil history.on(Date.new(2025, 1, 1)), "never a later observation"
  end

  test "backfill reports a blocker instead of guessing when no provider is configured" do
    ExchangeRate.stubs(:provider).returns(nil)
    result = Zakat::RateBackfill.new(start_date: Date.new(2025, 1, 1), end_date: Date.new(2025, 1, 10), profiles: Zakat::Profile.none).call

    assert_equal :no_exchange_rate_provider_configured, result.blocked
    assert_equal 0, result.synced
  end
end
