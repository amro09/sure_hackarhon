require "test_helper"

class Zakat::ManualAssetTest < ActiveSupport::TestCase
  setup do
    @profile = zakat_profiles(:admin)
  end

  test "every kind in the list is accepted" do
    Zakat::ManualAsset::KINDS.each do |kind|
      asset = @profile.manual_assets.build(name: kind, kind: kind, amount: 10, currency: "USD")
      assert asset.valid?, "#{kind}: #{asset.errors.full_messages.to_sentence}"
    end
  end

  test "metals may be entered by weight alone; other kinds need a value" do
    assert @profile.manual_assets.build(name: "Ring", kind: "gold", weight_grams: 10, purity: 0.75, currency: "USD").valid?
    assert_not @profile.manual_assets.build(name: "Ring", kind: "gold", currency: "USD").valid?
    assert_not @profile.manual_assets.build(name: "Cash", kind: "cash", currency: "USD").valid?
  end

  test "personal jewellery applies only to gold and silver" do
    asset = @profile.manual_assets.build(name: "Shop stock", kind: "business_inventory", amount: 10, currency: "USD", usage: "personal_jewelry")

    assert_not asset.valid?
    assert asset.errors.include?(:usage)
  end

  test "rejects invalid purity, kind and negative values" do
    asset = @profile.manual_assets.build(name: "x", kind: "lottery", amount: -1, currency: "USD")
    assert_not asset.valid?
    assert asset.errors.include?(:kind)
    assert asset.errors.include?(:amount)

    gold = @profile.manual_assets.build(name: "Bar", kind: "gold", weight_grams: 10, purity: 1.5, currency: "USD")
    assert_not gold.valid?
    assert gold.errors.include?(:purity)
  end

  test "liabilities are separated from assets" do
    @profile.manual_assets.create!(name: "Loan from a friend", kind: "short_term_debt", amount: 50, currency: "USD")
    @profile.manual_assets.create!(name: "Cash", kind: "cash", amount: 50, currency: "USD")

    assert_equal [ "Loan from a friend" ], @profile.manual_assets.liabilities.pluck(:name)
    assert_equal [ "Cash" ], @profile.manual_assets.assets.pluck(:name)
  end

  test "fields for other kinds are cleared on save" do
    asset = @profile.manual_assets.create!(name: "Debt", kind: "long_term_debt", amount: 10, currency: "USD", due_within_year_amount: 5, weight_grams: 3, collectability: "expected")

    assert_equal BigDecimal(5), asset.due_within_year_amount
    assert_nil asset.weight_grams
    assert_nil asset.collectability
  end
end
