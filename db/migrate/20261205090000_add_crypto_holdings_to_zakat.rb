# Crypto holdings are manual Zakat entries of kind "crypto" with their own
# nullable columns (spec SURE_CRYPTO_ZAKAT_IMPLEMENTATION v1.1 §5). Existing
# columns are not changed; the kind and amount-or-weight checks are replaced
# to admit the new kind, and restored on rollback.
class AddCryptoHoldingsToZakat < ActiveRecord::Migration[8.1]
  OLD_KINDS = "'cash','gold','silver','stocks','investment','business_inventory','commercial_real_estate','receivable','other_asset','short_term_debt','long_term_debt'".freeze

  def up
    change_table :zakat_manual_assets, bulk: true do |t|
      t.string :asset_id
      t.string :holding_ref
      t.string :asset_class
      t.string :holding_type
      t.decimal :quantity, precision: 38, scale: 18
      t.decimal :unit_price, precision: 19, scale: 8
      t.string :price_currency
      t.string :price_source
      t.date :priced_on
      t.string :purpose
      t.string :access_status
      t.decimal :owned_share, precision: 5, scale: 4
      t.string :policy_id
    end
    add_column :zakat_profiles, :crypto_demo_mode, :boolean, null: false, default: false

    remove_check_constraint :zakat_manual_assets, name: "chk_zakat_manual_assets_kind"
    add_check_constraint :zakat_manual_assets, "kind IN (#{OLD_KINDS},'crypto')", name: "chk_zakat_manual_assets_kind"
    remove_check_constraint :zakat_manual_assets, name: "chk_zakat_manual_assets_amount_or_weight"
    add_check_constraint :zakat_manual_assets, "amount IS NOT NULL OR weight_grams IS NOT NULL OR kind = 'crypto'",
                         name: "chk_zakat_manual_assets_amount_or_weight"

    add_check_constraint :zakat_manual_assets,
                         "kind <> 'crypto' OR (asset_id IS NOT NULL AND holding_ref IS NOT NULL AND quantity IS NOT NULL AND asset_class IS NOT NULL AND holding_type IS NOT NULL)",
                         name: "chk_zakat_manual_assets_crypto_required"
    add_check_constraint :zakat_manual_assets,
                         "asset_class IS NULL OR asset_class IN ('currency_like','resale_token','stablecoin','utility','security','nft','unknown')",
                         name: "chk_zakat_manual_assets_asset_class"
    add_check_constraint :zakat_manual_assets,
                         "holding_type IS NULL OR holding_type IN ('spot','staked','lent','collateral','derivative','other')",
                         name: "chk_zakat_manual_assets_holding_type"
    add_check_constraint :zakat_manual_assets,
                         "purpose IS NULL OR purpose IN ('savings','resale','personal_use','unknown')",
                         name: "chk_zakat_manual_assets_purpose"
    add_check_constraint :zakat_manual_assets,
                         "access_status IS NULL OR access_status IN ('accessible','locked','lost','frozen','unknown')",
                         name: "chk_zakat_manual_assets_access_status"
    add_check_constraint :zakat_manual_assets, "quantity IS NULL OR quantity >= 0", name: "chk_zakat_manual_assets_quantity"
    add_check_constraint :zakat_manual_assets, "unit_price IS NULL OR unit_price > 0", name: "chk_zakat_manual_assets_unit_price"
    add_check_constraint :zakat_manual_assets, "owned_share IS NULL OR (owned_share > 0 AND owned_share <= 1)",
                         name: "chk_zakat_manual_assets_owned_share"

    add_index :zakat_manual_assets, %i[profile_id asset_id holding_ref], unique: true,
              where: "kind = 'crypto'", name: "index_zakat_manual_assets_unique_crypto_holding"
  end

  def down
    remove_index :zakat_manual_assets, name: "index_zakat_manual_assets_unique_crypto_holding"
    %w[owned_share unit_price quantity access_status purpose holding_type asset_class crypto_required].each do |name|
      remove_check_constraint :zakat_manual_assets, name: "chk_zakat_manual_assets_#{name}"
    end
    execute "DELETE FROM zakat_manual_assets WHERE kind = 'crypto'"
    remove_check_constraint :zakat_manual_assets, name: "chk_zakat_manual_assets_amount_or_weight"
    add_check_constraint :zakat_manual_assets, "amount IS NOT NULL OR weight_grams IS NOT NULL", name: "chk_zakat_manual_assets_amount_or_weight"
    remove_check_constraint :zakat_manual_assets, name: "chk_zakat_manual_assets_kind"
    add_check_constraint :zakat_manual_assets, "kind IN (#{OLD_KINDS})", name: "chk_zakat_manual_assets_kind"

    remove_column :zakat_profiles, :crypto_demo_mode
    change_table :zakat_manual_assets, bulk: true do |t|
      t.remove :asset_id, :holding_ref, :asset_class, :holding_type, :quantity, :unit_price, :price_currency,
               :price_source, :priced_on, :purpose, :access_status, :owned_share, :policy_id
    end
  end
end
