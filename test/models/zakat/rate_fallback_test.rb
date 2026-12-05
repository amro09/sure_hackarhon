require "test_helper"

# Rates for the Zakat code: the configured provider first, then a fallback
# when the newest rate is FALLBACK_AFTER old, then (metals) the member's own
# price, else missing. Every provider is a mock; nothing reaches the network.
class Zakat::RateFallbackTest < ActiveSupport::TestCase
  setup do
    @date = Date.new(2026, 12, 4)
    ExchangeRate.where(from_currency: %w[USD XAU XAG], to_currency: %w[ILS USD]).delete_all
    # A configured provider other than the fallback, so the fallback applies.
    ExchangeRate.stubs(:provider_name).returns("twelve_data")
    @primary = mock("configured provider")
    @primary.stubs(:usd_cross?).returns(false)
    ExchangeRate.stubs(:provider).returns(@primary)
    @fallback = mock("frankfurter")
  end

  def ok(from, to, rate, date = @date)
    Provider::Response.new(success?: true, data: Provider::ExchangeRateConcept::Rate.new(date: date, from: from, to: to, rate: rate), error: nil)
  end

  def down
    Provider::Response.new(success?: false, data: nil, error: Provider::Error.new("unreachable", failure_code: :unreachable))
  end

  def stored(from, to, rate, date)
    ExchangeRate.create!(from_currency: from, to_currency: to, rate: rate, date: date)
  end

  def fallback_answers(response)
    Provider::Frankfurter.stubs(:new).with(timeout: 3, max_retries: 0).returns(@fallback)
    @fallback.stubs(:fetch_exchange_rate).returns(response)
  end

  def ils_profile
    Zakat::Profile.create!(user: users(:empty), family: families(:empty), currency: "ILS", methodology: "hanafi", nisab_basis: "gold")
  end

  test "the configured provider's fresh rate is used, labelled with that provider" do
    @primary.expects(:fetch_exchange_rate).with(from: "USD", to: "ILS", date: @date).returns(ok("USD", "ILS", 3.7))
    Provider::Frankfurter.expects(:new).never

    rate = Zakat::RateFallback.new.find(from: "USD", to: "ILS", date: @date)

    assert_equal BigDecimal("3.7"), rate.rate
    assert_equal "twelve_data", rate.provider
    assert_not rate.fallback
  end

  test "a stored rate less than two days old is used without asking the fallback" do
    stored("USD", "ILS", 3.6, @date - 1)
    @primary.stubs(:fetch_exchange_rate).returns(down)
    Provider::Frankfurter.expects(:new).never

    rate = Zakat::RateFallback.new.find(from: "USD", to: "ILS", date: @date)

    assert_equal BigDecimal("3.6"), rate.rate
    assert_equal @date - 1, rate.date
    assert_not rate.fallback
  end

  test "a stored rate two days old or more sends the lookup to the fallback, which is stored and labelled" do
    stored("USD", "ILS", 3.5, @date - Zakat::RateFallback::FALLBACK_AFTER)
    @primary.stubs(:fetch_exchange_rate).returns(down)
    fallback_answers(ok("USD", "ILS", 3.72))
    ExchangeRate::BalanceRefresh.expects(:enqueue).with(anything, has_entries(source: "Zakat::RateFallback", provider: "frankfurter"))

    rate = Zakat::RateFallback.new.find(from: "USD", to: "ILS", date: @date)

    assert_equal BigDecimal("3.72"), rate.rate
    assert_equal "frankfurter", rate.provider
    assert rate.fallback
    assert_equal BigDecimal("3.72"), ExchangeRate.find_by!(from_currency: "USD", to_currency: "ILS", date: @date).rate
  end

  test "a fallback answer older than the five-day window is not a live rate" do
    @primary.stubs(:fetch_exchange_rate).returns(down)
    fallback_answers(ok("USD", "ILS", 3.72, @date - 6))

    assert_nil Zakat::RateFallback.new.find(from: "USD", to: "ILS", date: @date)
    assert_not ExchangeRate.exists?(from_currency: "USD", to_currency: "ILS")
  end

  test "the configured provider is never its own fallback" do
    ExchangeRate.stubs(:provider_name).returns("frankfurter")
    @primary.stubs(:fetch_exchange_rate).returns(down)
    Provider::Frankfurter.expects(:new).never

    assert_nil Zakat::RateFallback.new.find(from: "USD", to: "ILS", date: @date)
  end

  test "an unreachable fallback is skipped for a while, and the failure is logged without details" do
    Rails.stubs(:cache).returns(ActiveSupport::Cache::MemoryStore.new)
    @primary.stubs(:fetch_exchange_rate).returns(down)
    Provider::Frankfurter.stubs(:new).returns(@fallback)
    @fallback.expects(:fetch_exchange_rate).once.returns(down)
    Rails.logger.expects(:warn).with { |message| message.include?("frankfurter") && !message.include?("unreachable") }.at_least_once
    Rails.logger.stubs(:warn).with { |message| !message.include?("frankfurter") }

    assert_nil Zakat::RateFallback.new.find(from: "USD", to: "ILS", date: @date)
    assert_nil Zakat::RateFallback.new.find(from: "EUR", to: "ILS", date: @date)
  end

  test "metals have no fallback: with every provider down the member's own price is used" do
    @primary.stubs(:fetch_exchange_rate).returns(down)
    Provider::Frankfurter.expects(:new).never

    prices = Zakat::MetalPrices.new(currency: "USD", date: @date, manual: { gold: 110 }, manual_on: @date - 3)

    assert prices.gold.manual?
    assert_equal BigDecimal(110), prices.gold.per_gram
    assert_equal @date - 3, prices.gold.date
  end

  test "metals with every provider down and no price of the member's own are missing" do
    @primary.stubs(:fetch_exchange_rate).returns(down)
    Provider::Frankfurter.expects(:new).never

    prices = Zakat::MetalPrices.new(currency: "USD", date: @date)

    assert prices.gold.missing?
    assert prices.silver.missing?
    assert_nil prices.gold.per_gram
  end

  test "a live metal price carries the provider that gave it and its date" do
    stored("XAU", "USD", 100 * Zakat::TROY_OUNCE_GRAMS, @date - 1)

    gold = Zakat::MetalPrices.new(currency: "USD", date: @date).gold

    assert gold.live?
    assert_equal "twelve_data", gold.provider
    assert_equal @date - 1, gold.date
  end

  test "a USD account converts to ILS through the fallback" do
    profile = ils_profile
    account = families(:empty).accounts.create!(name: "Dollar savings", balance: 1000, currency: "USD", owner: users(:empty), accountable: Depository.new(subtype: "savings"))
    @primary.stubs(:fetch_exchange_rate).returns(down)
    fallback_answers(ok("USD", "ILS", 3.7))

    item = Zakat::AssetCollector.new(profile, date: @date).items.find { |entry| entry.account_id == account.id }

    assert_equal BigDecimal(3700), item.value
  end

  test "with every provider down the USD account is a missing conversion, never 1:1" do
    profile = ils_profile
    account = families(:empty).accounts.create!(name: "Dollar savings", balance: 1000, currency: "USD", owner: users(:empty), accountable: Depository.new(subtype: "savings"))
    @primary.stubs(:fetch_exchange_rate).returns(down)
    fallback_answers(down)

    collector = Zakat::AssetCollector.new(profile, date: @date)

    assert_nil collector.items.find { |entry| entry.account_id == account.id }.value
    assert_includes collector.missing.map { |info| [ info.key, info.name ] }, [ :conversion, "Dollar savings" ]
  end
end
