require "test_helper"

class Zakat::MetalPricesTest < ActiveSupport::TestCase
  Rate = Provider::ExchangeRateConcept::Rate

  setup do
    @date = Date.new(2026, 12, 4)
  end

  test "converts the live troy-ounce rate to a price per gram with its source" do
    ExchangeRate.stubs(:find_or_fetch_rate).with(from: "XAU", to: "ILS", date: @date).returns(Rate.new(date: @date, from: "XAU", to: "ILS", rate: 12089))
    ExchangeRate.stubs(:find_or_fetch_rate).with(from: "XAG", to: "ILS", date: @date).returns(Rate.new(date: @date, from: "XAG", to: "ILS", rate: BigDecimal("147.43")))

    prices = Zakat::MetalPrices.new(currency: "ILS", date: @date)

    assert prices.gold.live?
    # F-APP-05: the per-gram price is kept exact (no 4-dp rounding before the
    # Nisab is computed); it still rounds to the familiar display values.
    assert_equal BigDecimal(12089) / Zakat::TROY_OUNCE_GRAMS, prices.gold.per_gram
    assert_equal BigDecimal("147.43") / Zakat::TROY_OUNCE_GRAMS, prices.silver.per_gram
    assert_equal BigDecimal("388.6704"), prices.gold.per_gram.round(4)
    assert_equal BigDecimal("4.7400"), prices.silver.per_gram.round(4)
    assert_equal "XAU/ILS", prices.gold.pair
    assert_equal @date, prices.gold.date
    assert prices.complete?
  end

  test "falls back to the user's own price when there is no live rate" do
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)

    prices = Zakat::MetalPrices.new(currency: "USD", date: @date, manual: { gold: 90, silver: nil }, manual_on: Date.new(2026, 12, 1))

    assert prices.gold.manual?
    assert_equal BigDecimal(90), prices.gold.per_gram
    assert_equal Date.new(2026, 12, 1), prices.gold.date
    assert prices.silver.missing?
    assert_equal [ :silver ], prices.missing_metals
    assert_not prices.complete?
  end

  test "a lookup error is a missing price, never a 1:1 rate" do
    ExchangeRate.stubs(:find_or_fetch_rate).raises(StandardError, "provider down")

    prices = Zakat::MetalPrices.new(currency: "USD", date: @date)

    assert prices.gold.missing?
    assert_nil prices.gold.per_gram
  end

  test "an unusable stored rate is ignored" do
    ExchangeRate.stubs(:find_or_fetch_rate).returns(Rate.new(date: @date, from: "XAU", to: "USD", rate: 0))

    assert Zakat::MetalPrices.new(currency: "USD", date: @date).gold.missing?
  end

  test "a simulation override wins without a lookup" do
    ExchangeRate.expects(:find_or_fetch_rate).never

    prices = Zakat::MetalPrices.new(currency: "USD", date: @date, overrides: { gold: 100, silver: 1 }, lookup: false)

    assert prices.gold.simulated?
    assert_equal BigDecimal(100), prices.gold.per_gram
  end
end
