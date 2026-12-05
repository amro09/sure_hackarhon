require "test_helper"

# Spec v1.1 §8, T01–T17 (synthetic prices, not market quotes), run through
# the real engine. The spec's hypothetical Nisab of 10,000 ILS is produced by
# a synthetic gold price of 10,000 / 85 ILS per gram (gold basis), passed as
# a price override so that the Nisab is exactly 10,000.
class Zakat::CryptoCalculatorTest < ActiveSupport::TestCase
  GOLD = BigDecimal(10_000) / 85

  setup do
    @date = Date.new(2026, 12, 4)
    @user = users(:empty)
    @family = families(:empty)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "USD", to: "ILS"))
                .returns(OpenStruct.new(rate: BigDecimal("3.7"), date: @date))
  end

  def profile_for(methodology = "hanafi", demo: true)
    Zakat::Profile.create!(user: @user, family: @family, currency: "ILS", methodology: methodology, nisab_basis: "gold",
                           crypto_demo_mode: demo)
  end

  def btc(profile, value: nil, quantity: nil, **attrs)
    quantity ||= BigDecimal(value.to_s) / 100_000
    profile.manual_assets.create!({
      name: "Bitcoin", kind: "crypto", currency: "ILS", asset_id: "bitcoin", holding_ref: "Wallet #{SecureRandom.hex(3)}",
      asset_class: "currency_like", holding_type: "spot", quantity: quantity, owned_share: 1, access_status: "accessible",
      purpose: "savings", acquired_on: @date - 400, unit_price: 100_000, price_currency: "ILS", priced_on: @date,
      price_source: "Synthetic test price"
    }.merge(attrs))
  end

  def cash(profile, amount, name: "Cash")
    profile.manual_assets.create!(name: name, kind: "cash", amount: amount, currency: "ILS")
  end

  def calculate(profile, hawl_start: nil, **overrides)
    Zakat::Calculator.new(profile, date: @date, hawl_start: hawl_start,
                                   overrides: { prices: { gold: GOLD, silver: 1 } }.merge(overrides)).result
  end

  def crypto_line(result, name = "Bitcoin")
    result.lines.find { |line| line.name == name }
  end

  test "the synthetic gold price gives a Nisab of exactly 10,000 ILS" do
    assert_equal BigDecimal(10_000), calculate(profile_for).nisab
  end

  test "T01: 0.1 BTC × 100,000 ILS contributes 10,000; Zakat 250 in demo mode" do
    profile = profile_for
    btc(profile, quantity: "0.1")
    result = calculate(profile)

    line = crypto_line(result)
    assert_equal BigDecimal(10_000), line.zakatable
    assert_equal [ "CZ01", :eligible ], [ line.crypto[:cz_code], line.crypto[:state] ]
    assert_equal :crypto_policy, line.rule
    assert_equal [ :due, BigDecimal(250) ], [ result.status, result.zakat_due ]
    assert_equal :demo, result.crypto_mode
  end

  test "T02: BTC 4,000 + cash 7,000 = 11,000; Zakat 275" do
    profile = profile_for
    btc(profile, value: 4_000)
    cash(profile, 7_000)
    result = calculate(profile)

    assert_equal BigDecimal(11_000), result.net_wealth
    assert_equal BigDecimal(275), result.zakat_due
  end

  test "T03: BTC 9,999 alone is below Nisab; zero only because the assessment is complete" do
    profile = profile_for
    btc(profile, value: 9_999)
    result = calculate(profile)

    assert_equal :below_nisab, result.status
    assert_equal BigDecimal(0), result.zakat_due
    assert result.complete?
  end

  test "T04: BTC 10,000 with a debt of 1,000: nothing under a deducting school, 250 under Shafi'i" do
    hanafi = profile_for("hanafi")
    btc(hanafi, value: 10_000)
    hanafi.manual_assets.create!(name: "Debt", kind: "short_term_debt", amount: 1_000, currency: "ILS")
    result = calculate(hanafi)
    assert_equal [ BigDecimal(9_000), :below_nisab, BigDecimal(0) ], [ result.net_wealth, result.status, result.zakat_due ]

    shafii = calculate(hanafi, rules: Zakat::Rulebook.current.resolve("shafii"), methodology: "shafii")
    assert_equal BigDecimal(250), shafii.zakat_due, "the debt rule is the school's, unchanged by crypto"
  end

  test "T05: BTC held for savings or for resale contributes the same" do
    profile = profile_for
    btc(profile, value: 12_000, purpose: "savings")
    btc(profile, value: 12_000, purpose: "resale", name: "Bitcoin 2")
    result = calculate(profile)

    assert_equal crypto_line(result).zakatable, crypto_line(result, "Bitcoin 2").zakatable
  end

  test "T06: 0.00001 BTC × 100,000 contributes exactly 1 ILS, not rounded to zero" do
    profile = profile_for
    btc(profile, quantity: "0.00001")
    assert_equal BigDecimal(1), crypto_line(calculate(profile)).zakatable
  end

  test "T07: BTC 12,000 with an unknown Hawl (no acquisition date) needs data; no final amount" do
    profile = profile_for
    btc(profile, value: 12_000, acquired_on: nil)
    result = calculate(profile)

    assert_equal [ :needs_data, :hawl_unknown ], crypto_line(result).crypto.values_at(:state, :reason_key)
    assert_equal :missing_information, result.status
    assert_nil result.zakat_due
  end

  test "T08: production mode (policy not approved): BTC 12,000 is for review; no final amount" do
    profile = profile_for(demo: false)
    btc(profile, value: 12_000)
    result = calculate(profile)

    assert_equal [ :requires_review, :policy_not_approved ], crypto_line(result).crypto.values_at(:state, :reason_key)
    assert_not crypto_line(result).included
    assert_equal [ :requires_review, nil, :production ], [ result.status, result.zakat_due, result.crypto_mode ]
    assert_equal BigDecimal(0), result.known_subtotal
  end

  test "T09: BTC 12,000 + an unknown NFT: known subtotal 12,000, conditional estimate 300, no final amount" do
    profile = profile_for
    btc(profile, value: 12_000)
    btc(profile, name: "Art token", asset_id: "some-nft", asset_class: "nft", quantity: 1, unit_price: nil, priced_on: nil)
    result = calculate(profile)

    assert_equal :partial_estimate, result.status
    assert_nil result.zakat_due
    assert_equal BigDecimal(12_000), result.known_subtotal
    assert_equal BigDecimal(300), result.conditional_estimate
    assert_equal [ "CZ07", :requires_review ], crypto_line(result, "Art token").crypto.values_at(:cz_code, :state)
  end

  test "T10: a stablecoin is for review; no 1 USD peg is assumed" do
    profile = profile_for
    btc(profile, name: "USDT", asset_id: "tether", asset_class: "stablecoin", quantity: 5_000, unit_price: "0.97", price_currency: "USD")
    result = calculate(profile)

    assert_equal [ "CZ04", :requires_review ], crypto_line(result, "USDT").crypto.values_at(:cz_code, :state)
    assert_equal [ :requires_review, nil ], [ result.status, result.zakat_due ]
  end

  test "T11: a lost wallet is for review, not exempt" do
    profile = profile_for
    btc(profile, value: 12_000, access_status: "lost")
    result = calculate(profile)

    assert_equal [ "CZ10", :requires_review ], crypto_line(result).crypto.values_at(:cz_code, :state)
    assert_nil result.zakat_due
  end

  test "T12: a past valuation date without a price of that date needs data; today's price is not used" do
    profile = profile_for
    btc(profile, value: 12_000, priced_on: @date)
    past = Zakat::Calculator.new(profile, date: @date - 60, overrides: { prices: { gold: GOLD, silver: 1 } }).result

    assert_equal [ :needs_data, :price_after_date ], past.lines.first.crypto.values_at(:state, :reason_key)
    assert_nil past.zakat_due
  end

  test "T13: the same holding cannot be counted twice" do
    profile = profile_for
    btc(profile, value: 12_000, holding_ref: "Ledger")
    assert_raises(ActiveRecord::RecordInvalid) { btc(profile, value: 12_000, holding_ref: "Ledger") }
    assert_equal BigDecimal(12_000), calculate(profile).total_assets
  end

  test "T15: a coin sold before the valuation date counts only as the cash it became" do
    profile = profile_for
    btc(profile, quantity: 0)
    cash(profile, 12_000, name: "Sale proceeds")
    result = calculate(profile)

    assert_equal :not_due, crypto_line(result).crypto[:state]
    assert_equal BigDecimal(12_000), result.total_assets
    assert_equal BigDecimal(300), result.zakat_due
  end

  test "T16: BTC below Nisab with an unresolved token is a partial estimate, never zero" do
    profile = profile_for
    btc(profile, value: 4_000)
    btc(profile, name: "Game token", asset_id: "game", asset_class: "utility", quantity: 100, unit_price: 1)
    result = calculate(profile)

    assert_equal :partial_estimate, result.status
    assert_nil result.zakat_due
    assert_nil result.conditional_estimate
    assert_equal BigDecimal(4_000), result.known_subtotal
  end

  test "T17: an interim dip follows the school's continuity rule, not a universal reset" do
    start = @date - 360
    account = @family.accounts.create!(name: "Checking", balance: 7_000, currency: "ILS", owner: @user,
                                       accountable: Depository.new(subtype: "checking"))
    account.balances.create!(date: start - 1, balance: 12_000, currency: "ILS", start_cash_balance: 12_000)
    account.balances.create!(date: start + 40, balance: 1_000, currency: "ILS", start_cash_balance: 1_000)
    account.balances.create!(date: start + 41, balance: 7_000, currency: "ILS", start_cash_balance: 7_000)

    hanafi = profile_for("hanafi")
    btc(hanafi, value: 4_000)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU", to: "ILS"))
                .returns(OpenStruct.new(rate: GOLD * Zakat::TROY_OUNCE_GRAMS, date: @date))

    start_and_end = calculate(hanafi, hawl_start: start)
    continuous = calculate(hanafi, hawl_start: start, rules: Zakat::Rulebook.current.resolve("shafii"), methodology: "shafii")

    assert_equal "start_and_end", start_and_end.rules["nisab_continuity"]
    assert_equal "continuous", continuous.rules["nisab_continuity"]
    assert_equal :eligible, crypto_line(start_and_end).crypto[:state]
    assert_equal :eligible, crypto_line(continuous).crypto[:state]
    assert_equal [ :due, BigDecimal(275) ], [ start_and_end.status, start_and_end.zakat_due ]
    assert continuous.continuity&.broken?, "the continuous rule breaks the Hawl on the dip"
    assert_not_equal :due, continuous.status
  end

  test "the Hawl scan counts crypto only where the calculation does" do
    profile = profile_for(demo: false)
    @family.accounts.create!(name: "Exchange", balance: 12_000, currency: "ILS", owner: @user, accountable: Crypto.new)
    btc(profile, value: 4_000)

    production = Zakat::HawlTracker.new(profile, today: @date)
    assert_empty production.send(:money_accounts), "a Crypto account is for review, so it does not keep a Hawl alive"
    assert_empty production.send(:manual_scan_items)

    profile.update!(crypto_demo_mode: true)
    demo = Zakat::HawlTracker.new(profile.reload, today: @date)
    assert_empty demo.send(:money_accounts)
    assert_equal [ "Bitcoin" ], demo.send(:manual_scan_items).map(&:name)
  end

  test "an eligible holding priced in USD is converted with the dated rate, exactly" do
    profile = profile_for
    btc(profile, quantity: "0.1", unit_price: 30_000, price_currency: "USD")
    assert_equal BigDecimal(11_100), crypto_line(calculate(profile)).zakatable
  end

  test "each line carries its CZ code, state, reason, sources, price, price date and source" do
    profile = profile_for
    btc(profile, value: 12_000)
    detail = crypto_line(calculate(profile)).crypto

    assert_equal %w[CR02 CR03], detail[:source_ids]
    assert_equal "crypto_nzf_draft_v1", detail[:policy_id]
    assert_equal [ BigDecimal(100_000), "ILS", @date, "Synthetic test price" ], detail.values_at(:unit_price, :price_currency, :priced_on, :price_source)
  end

  test "a Crypto account in Sure is for review in both modes, and counts once when excluded in favour of holdings" do
    profile = profile_for
    account = @family.accounts.create!(name: "Exchange", balance: 12_000, currency: "ILS", owner: @user, accountable: Crypto.new)
    result = calculate(profile)
    assert_equal [ "CZ13", :requires_review ], crypto_line(result, "Exchange").crypto.values_at(:cz_code, :state)
    assert_equal :requires_review, result.status

    profile.account_settings.create!(account: account, treatment: "exclude")
    btc(profile, value: 12_000)
    result = calculate(profile.reload)
    assert_equal BigDecimal(12_000), result.total_assets
    assert_equal BigDecimal(300), result.zakat_due
  end

  test "without crypto the result is the same in both modes and with crypto handling off" do
    profile = profile_for
    cash(profile, 12_000)
    demo = calculate(profile)
    production = calculate(profile, crypto_demo_mode: false)
    ClimateControl.modify(ZAKAT_CRYPTO_ENABLED: "false") { @off = calculate(profile) }

    fields = ->(r) { r.to_h.except(:known_subtotal, :conditional_estimate, :crypto_mode, :continuity, :prices).merge(lines: r.lines.map(&:to_h)) }
    assert_equal fields.call(@off), fields.call(demo)
    assert_equal fields.call(@off), fields.call(production)
    assert_nil demo.known_subtotal
    assert_nil demo.conditional_estimate
    assert(demo.lines.none? { |line| line.to_h.key?(:crypto) })
  end

  test "with crypto handling off, a Crypto account counts at market value as before" do
    profile = profile_for
    @family.accounts.create!(name: "Exchange", balance: 12_000, currency: "ILS", owner: @user, accountable: Crypto.new)
    btc(profile, value: 5_000)
    ClimateControl.modify(ZAKAT_CRYPTO_ENABLED: "false") { @off = calculate(profile) }

    assert_equal :market_value, crypto_line(@off, "Exchange").reason
    assert_nil crypto_line(@off)
    assert_equal BigDecimal(300), @off.zakat_due
  end
end
