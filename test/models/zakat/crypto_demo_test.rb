require "test_helper"

# The judge demo (SYNTHETIC data): demo mode 275; production mode for review
# with no final amount; an NFT makes it a partial estimate.
class Zakat::CryptoDemoTest < ActiveSupport::TestCase
  setup do
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "the three scenarios match the spec" do
    demo, production, with_nft = Zakat::CryptoDemo.new(date: Date.new(2026, 12, 4)).run

    assert_equal [ :demo, :due, BigDecimal(275), BigDecimal(10_000) ], [ demo.mode, demo.status, demo.zakat_due, demo.nisab ]
    assert_equal [ :production, :requires_review, nil, BigDecimal(7_000) ],
                 [ production.mode, production.status, production.zakat_due, production.known_subtotal ]
    assert_equal [ :partial_estimate, nil, BigDecimal(11_000), BigDecimal(275) ],
                 [ with_nft.status, with_nft.zakat_due, with_nft.known_subtotal, with_nft.conditional_estimate ]
  end

  test "it runs again without duplicating entries, on its own user only" do
    demo = Zakat::CryptoDemo.new(date: Date.new(2026, 12, 4))
    demo.run
    demo.run

    profile = demo.user.zakat_profile
    assert_equal 3, profile.manual_assets.count
    assert(profile.manual_assets.all? { |asset| asset.name.start_with?("SYNTHETIC") })
    assert_equal 1, demo.user.family.users.count
  end
end
