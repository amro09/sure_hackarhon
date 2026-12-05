require "test_helper"

# CZ01–CZ13 under crypto_nzf_draft_v1 (spec v1.1 §3), and the holding
# validations T13 (duplicate holding) and T14 (negative quantity, bad price).
class Zakat::CryptoClassifierTest < ActiveSupport::TestCase
  setup do
    @profile = zakat_profiles(:admin)
    @date = Date.new(2026, 12, 4)
  end

  def holding(**attrs)
    @profile.manual_assets.build({
      name: "BTC", kind: "crypto", currency: "ILS", asset_id: "bitcoin", holding_ref: "Hardware wallet",
      asset_class: "currency_like", holding_type: "spot", quantity: "0.1", owned_share: 1,
      access_status: "accessible", purpose: "savings", acquired_on: @date - 400,
      unit_price: 100_000, price_currency: "ILS", priced_on: @date, price_source: "Manual (synthetic)"
    }.merge(attrs))
  end

  def classify(**attrs)
    holding(**attrs).crypto_classification(date: @date)
  end

  test "CZ01: bitcoin held spot, accessible and priced is eligible under the draft policy" do
    result = classify
    assert_equal [ "CZ01", :eligible, :policy_currency_like ], [ result.cz_code, result.state, result.reason_key ]
    assert_includes result.source_ids, "CR02"
  end

  test "CZ02: litecoin is on the allowlist by asset id" do
    assert_equal [ "CZ02", :eligible ], classify(asset_id: "litecoin").then { [ it.cz_code, it.state ] }
  end

  test "an unlisted currency-like coin, or a ticker instead of an asset id, is for review (CZ13)" do
    [ "dogecoin", "BTC" ].each do |asset_id|
      result = classify(asset_id: asset_id)
      assert_equal [ "CZ13", :requires_review, :not_on_allowlist ], [ result.cz_code, result.state, result.reason_key ], asset_id
    end
  end

  test "T05: purpose does not change a currency-like coin" do
    assert_equal :eligible, classify(purpose: "resale").state
    assert_equal :eligible, classify(purpose: "savings").state
  end

  test "CZ03–CZ07: other asset classes are for review, never zero" do
    { "resale_token" => "CZ03", "stablecoin" => "CZ04", "utility" => "CZ05", "security" => "CZ06", "nft" => "CZ07", "unknown" => "CZ13" }.each do |asset_class, code|
      result = classify(asset_class: asset_class)
      assert_equal [ code, :requires_review ], [ result.cz_code, result.state ], asset_class
    end
  end

  test "CZ08, CZ11, CZ12: staked, lent, collateral and derivative holdings are for review" do
    { "staked" => "CZ08", "lent" => "CZ11", "collateral" => "CZ11", "derivative" => "CZ12", "other" => "CZ13" }.each do |type, code|
      result = classify(holding_type: type)
      assert_equal [ code, :requires_review ], [ result.cz_code, result.state ], type
    end
  end

  test "T11 / CZ10: a lost, frozen or locked holding is for review, not exempt" do
    %w[lost frozen locked].each do |status|
      result = classify(access_status: status)
      assert_equal [ "CZ10", :requires_review ], [ result.cz_code, result.state ], status
    end
  end

  test "CZ13 / NEEDS_DATA: unknown access, unconfirmed share, unknown Hawl, missing or late price" do
    assert_equal :access_unknown, classify(access_status: "unknown").reason_key
    assert_equal :share_unconfirmed, classify(owned_share: nil).reason_key
    assert_equal :hawl_unknown, classify(acquired_on: nil).reason_key
    assert_equal :price_missing, classify(unit_price: nil).reason_key
    assert_equal :price_missing, classify(priced_on: nil).reason_key
    assert_equal :price_after_date, classify(priced_on: @date + 1).reason_key
    assert_equal :price_stale, classify(priced_on: @date - 30).reason_key
    assert_equal :needs_data, classify(priced_on: @date - 30).state
  end

  test "T15: a holding with nothing left (sold) is not counted" do
    result = classify(quantity: 0)
    assert_equal [ :not_due, :quantity_zero ], [ result.state, result.reason_key ]
  end

  test "a Crypto account in Sure has no asset id and is for review" do
    assert_equal [ "CZ13", :requires_review ], [ Zakat::CryptoClassifier.account.cz_code, Zakat::CryptoClassifier.account.state ]
  end

  test "the policy is the draft crypto_nzf_draft_v1 with no approval" do
    policy = Zakat::CryptoPolicy.policy
    assert_equal "crypto_nzf_draft_v1", policy["id"]
    assert_equal "draft", policy["approval_status"]
    assert_nil policy["approved_by"]
    assert_nil policy["approved_at"]
    assert_not Zakat::CryptoPolicy.policy_approved?
    assert_equal %w[bitcoin litecoin], Zakat::CryptoPolicy.allowlist.keys
  end

  test "T13: the same holding (asset and wallet) cannot be entered twice; another wallet can" do
    holding.save!
    duplicate = holding
    assert_not duplicate.valid?
    assert duplicate.errors.include?(:asset_id)
    assert holding(holding_ref: "Exchange").valid?
  end

  test "T14: negative quantity, zero or negative price and a share above 1 are rejected" do
    { quantity: -1, unit_price: 0, owned_share: 1.5 }.each do |field, value|
      asset = holding(field => value)
      assert_not asset.valid?, field
      assert asset.errors.include?(field), field
    end
    assert_not holding(asset_class: "meme").valid?
    assert_not holding(price_currency: "XYZ1").valid?
  end

  test "a crypto holding records the policy id and needs no amount" do
    asset = holding
    assert asset.valid?, asset.errors.full_messages.to_sentence
    assert_equal "crypto_nzf_draft_v1", asset.policy_id
  end

  test "crypto fields are cleared on other kinds" do
    cash = @profile.manual_assets.build(name: "Cash", kind: "cash", amount: 10, currency: "USD", quantity: 5, asset_id: "bitcoin")
    assert cash.valid?
    assert_nil cash.quantity
    assert_nil cash.asset_id
  end
end
