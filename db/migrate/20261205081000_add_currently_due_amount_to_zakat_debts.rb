# The "currently_due" debt option deducts only what is already due and unpaid
# at the end of the Hawl, as the member confirms it. No existing column holds
# that figure (due_within_year_amount is the coming year's), so a nullable one
# is added; blank means unknown, never zero.
class AddCurrentlyDueAmountToZakatDebts < ActiveRecord::Migration[8.1]
  def change
    add_column :zakat_account_settings, :currently_due_amount, :decimal, precision: 19, scale: 4
    add_column :zakat_manual_assets, :currently_due_amount, :decimal, precision: 19, scale: 4

    add_check_constraint :zakat_account_settings,
                         "currently_due_amount IS NULL OR currently_due_amount >= 0",
                         name: "chk_zakat_account_settings_currently_due"
    add_check_constraint :zakat_manual_assets,
                         "currently_due_amount IS NULL OR currently_due_amount >= 0",
                         name: "chk_zakat_manual_assets_currently_due"
  end
end
