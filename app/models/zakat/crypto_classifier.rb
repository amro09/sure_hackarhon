# Classifies one crypto holding under the draft policy crypto_nzf_draft_v1
# (spec v1.1 §3, CZ01–CZ13). It returns what the policy says about the
# holding; it never decides the final obligation. In production mode the
# calculator turns ELIGIBLE into REQUIRES_REVIEW, because the policy is a
# draft.
#
# Order: unsupported products and access first (REQUIRES_REVIEW), then the
# asset class and the allowlist, then the data the valuation needs
# (NEEDS_DATA). Purpose does not change a currency-like coin (CR02, T05).
class Zakat::CryptoClassifier
  Classification = Data.define(:cz_code, :state, :reason_key, :source_ids) do
    def eligible? = state == :eligible
    def unresolved? = Zakat::CryptoPolicy::UNRESOLVED_STATES.include?(state)
  end

  HOLDING_TYPE_CODES = {
    "staked" => [ "CZ08", %w[CR07] ],
    "lent" => [ "CZ11", %w[CR07] ],
    "collateral" => [ "CZ11", %w[CR07] ],
    "derivative" => [ "CZ12", %w[CR07 CR04] ]
  }.freeze

  ASSET_CLASS_CODES = {
    "resale_token" => [ "CZ03", %w[CR02 CR03 CR08] ],
    "stablecoin" => [ "CZ04", %w[CR05] ],
    "utility" => [ "CZ05", %w[CR02 CR05] ],
    "security" => [ "CZ06", %w[CR05] ],
    "nft" => [ "CZ07", %w[CR02 CR03] ]
  }.freeze

  # A Crypto account in Sure has a value but no asset id, so the policy
  # cannot say which coin it is: always for review (CZ13).
  def self.account
    Classification.new(cz_code: "CZ13", state: :requires_review, reason_key: :account_asset_unknown, source_ids: [])
  end

  def initialize(asset, date:)
    @asset = asset
    @date = date
  end

  def call
    product_review || access_check || class_check || data_check || eligible
  end

  private
    attr_reader :asset, :date

    def result(cz_code, state, reason_key, source_ids = [])
      Classification.new(cz_code: cz_code, state: state, reason_key: reason_key, source_ids: source_ids)
    end

    def product_review
      if (code = HOLDING_TYPE_CODES[asset.holding_type])
        return result(code.first, :requires_review, :"holding_#{asset.holding_type}", code.last)
      end
      result("CZ13", :requires_review, :holding_other) if asset.holding_type == "other"
    end

    def access_check
      case asset.access_status
      when "locked", "lost", "frozen" then result("CZ10", :requires_review, :"access_#{asset.access_status}", %w[CR07])
      when nil, "unknown" then result("CZ13", :needs_data, :access_unknown)
      end
    end

    def class_check
      if (code = ASSET_CLASS_CODES[asset.asset_class])
        return result(code.first, :requires_review, :"class_#{asset.asset_class}", code.last)
      end
      return result("CZ13", :requires_review, :class_unknown) unless asset.asset_class == "currency_like"

      result("CZ13", :requires_review, :not_on_allowlist) unless allowlisted
    end

    def data_check
      code = allowlisted.fetch("cz_code")
      sources = allowlisted.fetch("source_ids")
      return result(code, :needs_data, :quantity_missing, sources) if asset.quantity.nil?
      return result(code, :not_due, :quantity_zero, sources) if asset.quantity.zero?
      return result(code, :needs_data, :share_unconfirmed, sources) if asset.owned_share.nil?
      return result(code, :needs_data, :hawl_unknown, sources) if asset.acquired_on.nil?
      return result(code, :not_due, :acquired_after_date, sources) if asset.acquired_on > date
      return result(code, :needs_data, :price_missing, sources) if asset.unit_price.nil? || asset.priced_on.nil? || asset.price_currency.blank?
      return result(code, :needs_data, :price_after_date, sources) if asset.priced_on > date

      result(code, :needs_data, :price_stale, sources) if (date - asset.priced_on).to_i > Zakat::CryptoPolicy.max_price_age
    end

    def eligible
      result(allowlisted.fetch("cz_code"), :eligible, :policy_currency_like, allowlisted.fetch("source_ids"))
    end

    def allowlisted
      Zakat::CryptoPolicy.allowlisted(asset.asset_id)
    end
end
