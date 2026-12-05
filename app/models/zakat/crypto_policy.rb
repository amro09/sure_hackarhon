# Crypto Zakat settings: the one draft policy (crypto_nzf_draft_v1, CR02),
# the allowlist of currency-like coins by asset id, and the feature flag.
#
# The flag ZAKAT_CRYPTO_ENABLED (default "true") turns the whole crypto
# handling off: with it off, crypto holdings are hidden and Crypto accounts
# are counted as before (at market value).
module Zakat::CryptoPolicy
  CONFIG_PATH = Rails.root.join("config/zakat/crypto_assets.yml")

  STATES = %i[eligible not_due needs_data requires_review partial_estimate].freeze
  UNRESOLVED_STATES = %i[needs_data requires_review].freeze
  ASSET_CLASSES = %w[currency_like resale_token stablecoin utility security nft unknown].freeze
  HOLDING_TYPES = %w[spot staked lent collateral derivative other].freeze
  PURPOSES = %w[savings resale personal_use unknown].freeze
  ACCESS_STATUSES = %w[accessible locked lost frozen unknown].freeze

  def self.enabled?
    ENV.fetch("ZAKAT_CRYPTO_ENABLED", "true") == "true"
  end

  def self.config
    @config ||= YAML.safe_load_file(CONFIG_PATH, permitted_classes: [ Date ]).freeze
  end

  def self.policy
    config.fetch("policy")
  end

  def self.policy_id
    policy.fetch("id")
  end

  # Production never treats the draft as approved, whatever the file says,
  # unless it records who approved it and when.
  def self.policy_approved?
    policy["approval_status"] == "approved" && policy["approved_by"].present? && policy["approved_at"].present?
  end

  def self.allowlisted(asset_id)
    config.fetch("currency_like")[asset_id.to_s]
  end

  def self.allowlist
    config.fetch("currency_like")
  end

  def self.max_price_age
    config.fetch("max_price_age_days").to_i
  end
end
