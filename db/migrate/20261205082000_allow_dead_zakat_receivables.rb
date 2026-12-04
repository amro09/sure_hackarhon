# Rulebook v2 (receivables) distinguishes a "dead" debt, which carries no
# Zakat. Only the collectability check constraint changes.
class AllowDeadZakatReceivables < ActiveRecord::Migration[8.1]
  def up
    remove_check_constraint :zakat_manual_assets, name: "chk_zakat_manual_assets_collectability"
    add_check_constraint :zakat_manual_assets,
                         "collectability IS NULL OR collectability IN ('expected','doubtful','dead')",
                         name: "chk_zakat_manual_assets_collectability"
  end

  def down
    execute "UPDATE zakat_manual_assets SET collectability = 'doubtful' WHERE collectability = 'dead'"
    remove_check_constraint :zakat_manual_assets, name: "chk_zakat_manual_assets_collectability"
    add_check_constraint :zakat_manual_assets,
                         "collectability IS NULL OR collectability IN ('expected','doubtful')",
                         name: "chk_zakat_manual_assets_collectability"
  end
end
