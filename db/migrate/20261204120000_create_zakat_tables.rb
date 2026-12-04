class CreateZakatTables < ActiveRecord::Migration[8.1]
  def change
    create_table :zakat_profiles, id: :uuid do |t|
      t.references :family, null: false, foreign_key: { on_delete: :cascade }, type: :uuid
      t.references :user, null: false, foreign_key: { on_delete: :cascade }, type: :uuid, index: { unique: true }
      t.string :currency, null: false
      t.string :methodology, null: false
      t.string :custom_base_methodology
      t.jsonb :rule_overrides, null: false, default: {}
      t.jsonb :scholar_choices, null: false, default: {}
      t.string :nisab_basis, null: false
      t.date :hawl_start_on
      t.decimal :manual_gold_price_per_gram, precision: 19, scale: 4
      t.decimal :manual_silver_price_per_gram, precision: 19, scale: 4
      t.date :manual_prices_on
      t.boolean :notify_due, null: false, default: true
      t.boolean :notify_missing_info, null: false, default: true
      t.boolean :notify_nisab_changes, null: false, default: true
      t.boolean :notify_unpaid, null: false, default: true
      t.integer :reminder_days_before, null: false, default: 7
      t.jsonb :notification_log, null: false, default: {}
      t.string :calendar_feed_token, index: { unique: true }

      t.timestamps
    end

    add_check_constraint :zakat_profiles,
                         "methodology IN ('hanafi','maliki','shafii','hanbali','custom')",
                         name: "chk_zakat_profiles_methodology"
    add_check_constraint :zakat_profiles,
                         "custom_base_methodology IS NULL OR custom_base_methodology IN ('hanafi','maliki','shafii','hanbali')",
                         name: "chk_zakat_profiles_custom_base"
    add_check_constraint :zakat_profiles, "nisab_basis IN ('gold','silver')", name: "chk_zakat_profiles_nisab_basis"
    add_check_constraint :zakat_profiles,
                         "manual_gold_price_per_gram IS NULL OR manual_gold_price_per_gram > 0",
                         name: "chk_zakat_profiles_manual_gold_positive"
    add_check_constraint :zakat_profiles,
                         "manual_silver_price_per_gram IS NULL OR manual_silver_price_per_gram > 0",
                         name: "chk_zakat_profiles_manual_silver_positive"
    add_check_constraint :zakat_profiles,
                         "reminder_days_before BETWEEN 0 AND 60",
                         name: "chk_zakat_profiles_reminder_days"

    create_table :zakat_account_settings, id: :uuid do |t|
      t.references :profile, null: false, foreign_key: { to_table: :zakat_profiles, on_delete: :cascade }, type: :uuid
      t.references :account, null: false, foreign_key: { on_delete: :cascade }, type: :uuid
      t.string :treatment, null: false, default: "auto"
      t.string :intent
      t.decimal :ownership_ratio, precision: 5, scale: 4
      t.decimal :due_within_year_amount, precision: 19, scale: 4

      t.timestamps
    end

    add_index :zakat_account_settings, [ :profile_id, :account_id ], unique: true
    add_check_constraint :zakat_account_settings,
                         "treatment IN ('auto','include','exclude')",
                         name: "chk_zakat_account_settings_treatment"
    add_check_constraint :zakat_account_settings,
                         "intent IS NULL OR intent IN ('personal_use','trade','trade_waiting','rental','investment')",
                         name: "chk_zakat_account_settings_intent"
    add_check_constraint :zakat_account_settings,
                         "ownership_ratio IS NULL OR (ownership_ratio >= 0 AND ownership_ratio <= 1)",
                         name: "chk_zakat_account_settings_ownership_ratio"
    add_check_constraint :zakat_account_settings,
                         "due_within_year_amount IS NULL OR due_within_year_amount >= 0",
                         name: "chk_zakat_account_settings_due_within_year"

    create_table :zakat_manual_assets, id: :uuid do |t|
      t.references :profile, null: false, foreign_key: { to_table: :zakat_profiles, on_delete: :cascade }, type: :uuid
      t.string :name, null: false
      t.string :kind, null: false
      t.decimal :amount, precision: 19, scale: 4
      t.string :currency, null: false
      t.decimal :weight_grams, precision: 19, scale: 4
      t.decimal :purity, precision: 5, scale: 4
      t.string :usage
      t.string :collectability
      t.decimal :due_within_year_amount, precision: 19, scale: 4
      t.date :acquired_on
      t.date :valued_on
      t.text :note

      t.timestamps
    end

    add_check_constraint :zakat_manual_assets, "char_length(name) <= 255", name: "chk_zakat_manual_assets_name_length"
    add_check_constraint :zakat_manual_assets,
                         "kind IN ('cash','gold','silver','stocks','investment','business_inventory','commercial_real_estate','receivable','other_asset','short_term_debt','long_term_debt')",
                         name: "chk_zakat_manual_assets_kind"
    add_check_constraint :zakat_manual_assets, "amount IS NULL OR amount >= 0", name: "chk_zakat_manual_assets_amount"
    add_check_constraint :zakat_manual_assets, "weight_grams IS NULL OR weight_grams > 0", name: "chk_zakat_manual_assets_weight"
    add_check_constraint :zakat_manual_assets, "purity IS NULL OR (purity > 0 AND purity <= 1)", name: "chk_zakat_manual_assets_purity"
    add_check_constraint :zakat_manual_assets,
                         "usage IS NULL OR usage IN ('investment','personal_jewelry','trade','trade_waiting')",
                         name: "chk_zakat_manual_assets_usage"
    add_check_constraint :zakat_manual_assets,
                         "collectability IS NULL OR collectability IN ('expected','doubtful')",
                         name: "chk_zakat_manual_assets_collectability"
    add_check_constraint :zakat_manual_assets,
                         "due_within_year_amount IS NULL OR due_within_year_amount >= 0",
                         name: "chk_zakat_manual_assets_due_within_year"
    add_check_constraint :zakat_manual_assets,
                         "amount IS NOT NULL OR weight_grams IS NOT NULL",
                         name: "chk_zakat_manual_assets_amount_or_weight"

    create_table :zakat_calculations, id: :uuid do |t|
      t.references :profile, null: false, foreign_key: { to_table: :zakat_profiles, on_delete: :cascade }, type: :uuid
      t.date :hawl_start_on, null: false
      t.date :hawl_end_on, null: false
      t.string :hijri_label, null: false
      t.string :methodology, null: false
      t.jsonb :rules, null: false, default: {}
      t.integer :rulebook_version, null: false
      t.string :nisab_basis, null: false
      t.decimal :gold_price_per_gram, precision: 19, scale: 4, null: false
      t.decimal :silver_price_per_gram, precision: 19, scale: 4, null: false
      t.string :price_source, null: false
      t.date :prices_on, null: false
      t.decimal :nisab_amount, precision: 19, scale: 4, null: false
      t.decimal :total_assets, precision: 19, scale: 4, null: false
      t.decimal :total_deductions, precision: 19, scale: 4, null: false
      t.decimal :net_wealth, precision: 19, scale: 4, null: false
      t.decimal :rate, precision: 6, scale: 5, null: false
      t.decimal :zakat_due, precision: 19, scale: 4, null: false
      t.string :currency, null: false
      t.jsonb :breakdown, null: false, default: []
      t.jsonb :steps, null: false, default: []

      t.timestamps
    end

    add_index :zakat_calculations, [ :profile_id, :hawl_end_on ], unique: true
    add_check_constraint :zakat_calculations, "hawl_end_on > hawl_start_on", name: "chk_zakat_calculations_hawl_order"
    add_check_constraint :zakat_calculations, "zakat_due >= 0", name: "chk_zakat_calculations_due_non_negative"
    add_check_constraint :zakat_calculations,
                         "gold_price_per_gram > 0 AND silver_price_per_gram > 0",
                         name: "chk_zakat_calculations_prices_positive"

    create_table :zakat_payments, id: :uuid do |t|
      t.references :profile, null: false, foreign_key: { to_table: :zakat_profiles, on_delete: :cascade }, type: :uuid
      t.references :calculation, foreign_key: { to_table: :zakat_calculations, on_delete: :nullify }, type: :uuid
      t.references :transaction, foreign_key: { on_delete: :nullify }, type: :uuid, index: { unique: true, where: "transaction_id IS NOT NULL" }
      t.decimal :amount, precision: 19, scale: 4, null: false
      t.string :currency, null: false
      t.date :paid_on, null: false
      t.string :beneficiary
      t.string :beneficiary_category
      t.text :note

      t.timestamps
    end

    add_check_constraint :zakat_payments, "amount > 0", name: "chk_zakat_payments_amount_positive"
    add_check_constraint :zakat_payments,
                         "beneficiary_category IS NULL OR beneficiary_category IN ('poor','needy','administrators','reconciliation_of_hearts','freeing_captives','debtors','cause_of_allah','wayfarer')",
                         name: "chk_zakat_payments_beneficiary_category"
  end
end
