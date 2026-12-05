require "test_helper"

# What-if for crypto (P1): a hypothetical buy, a sale, and a price change.
# Gold 100 USD/g (Nisab 8,500). Nothing is ever saved.
class Zakat::CryptoSimulationTest < ActiveSupport::TestCase
  setup do
    @user = users(:family_member)
    @profile = Zakat::Profile.create!(user: @user, family: @user.family, currency: "USD", methodology: "hanafi",
                                      nisab_basis: "gold", hawl_start_on: Date.new(2026, 2, 18), crypto_demo_mode: true)
    @profile.manual_assets.create!(name: "Savings", kind: "cash", amount: 20_000, currency: "USD")
    @date = Date.new(2026, 12, 4)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: @date))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: @date))
  end

  def btc
    @profile.manual_assets.create!(name: "BTC", kind: "crypto", currency: "USD", asset_id: "bitcoin", holding_ref: "Ledger",
                                   asset_class: "currency_like", holding_type: "spot", quantity: "0.1", owned_share: 1,
                                   access_status: "accessible", acquired_on: Date.new(2025, 1, 1), unit_price: 100_000,
                                   price_currency: "USD", priced_on: @date)
  end

  def simulate(params = {})
    Zakat::Simulation.new(@profile.reload, params, date: @date)
  end

  def buy(amount, asset: "bitcoin")
    { "extras" => [ { "name" => "Buy", "kind" => "crypto_#{asset}", "amount" => amount.to_s } ] }
  end

  test "a hypothetical buy counts in demo mode and writes nothing" do
    assert_no_difference [ "Zakat::ManualAsset.count", "Zakat::Calculation.count" ] do
      simulation = simulate(buy(10_000))
      assert simulation.active?
      assert_equal BigDecimal(500), simulation.real.zakat_due
      assert_equal BigDecimal(750), simulation.simulated.zakat_due
      assert_equal "CZ01", simulation.simulated.crypto_lines.first.crypto[:cz_code]
    end
  end

  test "a hypothetical buy in production mode leaves no final amount" do
    @profile.update!(crypto_demo_mode: false)
    simulated = simulate(buy(10_000)).simulated

    assert_equal :requires_review, simulated.status
    assert_nil simulated.zakat_due
  end

  test "only allowlisted coins can be bought" do
    simulation = simulate(buy(10_000, asset: "dogecoin"))
    assert_includes simulation.errors, :kind
    assert_empty simulation.extras
  end

  test "a sale: the coin's value set to zero and the proceeds as cash give the same Zakat" do
    holding = btc
    simulation = simulate("item_values" => { "manual:#{holding.id}" => "0" },
                          "extras" => [ { "name" => "Proceeds", "kind" => "cash", "amount" => "10000" } ])

    assert_equal BigDecimal(750), simulation.real.zakat_due
    assert_equal BigDecimal(750), simulation.simulated.zakat_due
    assert_equal BigDecimal(0), simulation.simulated.crypto_lines.first.zakatable
  end

  test "a crypto price change moves every holding's value" do
    btc
    assert_equal BigDecimal(875), simulate("crypto_price_percent" => "50").simulated.zakat_due
    assert_equal BigDecimal(500), simulate("crypto_price_percent" => "-100").simulated.zakat_due

    out_of_range = simulate("crypto_price_percent" => "2000")
    assert_includes out_of_range.errors, :crypto_price_percent
    assert_nil out_of_range.crypto_price_percent
  end

  test "with crypto handling off, crypto kinds and the price change are not offered" do
    ClimateControl.modify(ZAKAT_CRYPTO_ENABLED: "false") do
      assert_equal Zakat::Simulation::EXTRA_KINDS, Zakat::Simulation.extra_kinds
      assert_nil simulate("crypto_price_percent" => "50").crypto_price_percent
    end
  end
end
