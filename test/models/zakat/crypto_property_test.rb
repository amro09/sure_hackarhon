require "test_helper"

# Property tests for crypto holdings (spec P1), seeded so a failure can be
# replayed (ZAKAT_PROPERTY_SEED). Holdings are built in memory and fed to the
# real calculator through a collector, so each trial writes nothing.
class Zakat::CryptoPropertyTest < ActiveSupport::TestCase
  GOLD = BigDecimal(10_000) / 85
  TRIALS = 60

  setup do
    @date = Date.new(2026, 12, 4)
    @seed = Integer(ENV.fetch("ZAKAT_PROPERTY_SEED", 20261205))
    @random = Random.new(@seed)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    @profile = Zakat::Profile.create!(user: users(:empty), family: families(:empty), currency: "ILS",
                                      methodology: "hanafi", nisab_basis: "gold", crypto_demo_mode: true)
  end

  def decimal(max, places)
    BigDecimal(@random.rand(1..(max * 10**places)).to_s) / 10**places
  end

  def holding(**attrs)
    Zakat::ManualAsset.new({
      id: SecureRandom.uuid, profile: @profile, name: "H#{@random.rand(10**6)}", kind: "crypto", currency: "ILS",
      asset_id: "bitcoin", holding_ref: "W#{@random.rand(10**6)}", asset_class: "currency_like", holding_type: "spot",
      quantity: decimal(2, 8), owned_share: 1, access_status: "accessible", purpose: "savings",
      acquired_on: @date - 400, unit_price: decimal(200_000, 2), price_currency: "ILS", priced_on: @date
    }.merge(attrs))
  end

  def unresolved_holding
    case @random.rand(4)
    when 0 then holding(asset_class: %w[stablecoin utility security nft unknown resale_token].sample(random: @random))
    when 1 then holding(holding_type: %w[staked lent collateral derivative other].sample(random: @random))
    when 2 then holding(access_status: %w[locked lost frozen unknown].sample(random: @random))
    else holding(priced_on: @date - @random.rand(8..400))
    end
  end

  def calculate(assets)
    collector = Zakat::AssetCollector.new(@profile, date: @date)
    items = assets.map { |asset| collector.send(:crypto_item, asset) }
    collector.define_singleton_method(:items) { items }
    Zakat::Calculator.new(@profile, date: @date, collector: collector, overrides: { prices: { gold: GOLD, silver: 1 } }).result
  end

  def outcome(result)
    [ result.status, result.zakat_due, result.total_assets, result.known_subtotal, result.conditional_estimate ]
  end

  test "splitting a holding across wallets never changes the total" do
    TRIALS.times do
      whole = holding
      parts = @random.rand(2..6)
      cuts = Array.new(parts - 1) { decimal(1, 8) * whole.quantity }.sort
      sizes = [ BigDecimal(0), *cuts, whole.quantity ].each_cons(2).map { |a, b| b - a }
      split = sizes.map { |size| holding(quantity: size, unit_price: whole.unit_price) }

      assert_equal calculate([ whole ]).total_assets, calculate(split).total_assets, "seed #{@seed}"
    end
  end

  test "the order of holdings never changes the result" do
    TRIALS.times do
      assets = Array.new(@random.rand(2..6)) { @random.rand < 0.3 ? unresolved_holding : holding }
      assert_equal outcome(calculate(assets)), outcome(calculate(assets.shuffle(random: @random))), "seed #{@seed}"
    end
  end

  test "a holding with zero quantity never changes the result" do
    TRIALS.times do
      assets = Array.new(@random.rand(1..4)) { holding }
      assert_equal outcome(calculate(assets)), outcome(calculate(assets + [ holding(quantity: 0) ])), "seed #{@seed}"
    end
  end

  test "ownership scales the contribution exactly" do
    TRIALS.times do
      share = BigDecimal(@random.rand(1..10_000).to_s) / 10_000
      asset = holding(owned_share: share)
      expected = asset.quantity * share * asset.unit_price
      assert_equal expected, calculate([ asset ]).total_assets, "seed #{@seed}"
    end
  end

  test "rounding happens once, after aggregation" do
    TRIALS.times do
      assets = Array.new(@random.rand(20..60)) { holding(quantity: BigDecimal(@random.rand(1..999).to_s) / 10**8, unit_price: decimal(300_000, 2)) }
      assets << holding(quantity: BigDecimal("0.1"), unit_price: 100_000) # keep the total above Nisab
      exact = assets.sum(BigDecimal(0)) { |asset| asset.quantity * asset.unit_price }
      result = calculate(assets)

      assert_equal exact, result.total_assets, "seed #{@seed}"
      assert_equal (exact * BigDecimal("0.025")).round(2), result.zakat_due, "seed #{@seed}"
    end
  end

  test "an unresolved holding never yields a complete assessment, in either mode" do
    TRIALS.times do
      assets = Array.new(@random.rand(0..4)) { holding } + [ unresolved_holding ]
      [ true, false ].each do |demo|
        @profile.crypto_demo_mode = demo
        result = calculate(assets.shuffle(random: @random))

        assert_nil result.zakat_due, "seed #{@seed}"
        assert_not result.complete?, "seed #{@seed}"
        assert_includes %i[partial_estimate requires_review missing_information], result.status, "seed #{@seed}"
      end
    end
  end

  test "production mode never counts crypto" do
    @profile.crypto_demo_mode = false
    TRIALS.times do
      result = calculate(Array.new(@random.rand(1..5)) { holding })
      assert_equal BigDecimal(0), result.total_assets, "seed #{@seed}"
      assert_nil result.zakat_due, "seed #{@seed}"
    end
  end

  test "a duplicate import of the same holding is refused" do
    10.times do
      asset = holding(id: nil)
      asset.save!
      duplicate = holding(id: nil, asset_id: asset.asset_id, holding_ref: asset.holding_ref)
      assert_not duplicate.valid?, "seed #{@seed}"
      assert_raises(ActiveRecord::RecordNotUnique) { duplicate.save!(validate: false) }
    end
  end
end
