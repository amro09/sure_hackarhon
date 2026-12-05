# Rulebook v2 adds the "palestine" methodology. Only the check constraints
# change; no column is altered.
class AllowPalestineZakatMethodology < ActiveRecord::Migration[8.1]
  def up
    remove_check_constraint :zakat_profiles, name: "chk_zakat_profiles_methodology"
    remove_check_constraint :zakat_profiles, name: "chk_zakat_profiles_custom_base"
    add_check_constraint :zakat_profiles,
                         "methodology IN ('palestine','hanafi','maliki','shafii','hanbali','custom')",
                         name: "chk_zakat_profiles_methodology"
    add_check_constraint :zakat_profiles,
                         "custom_base_methodology IS NULL OR custom_base_methodology IN ('palestine','hanafi','maliki','shafii','hanbali')",
                         name: "chk_zakat_profiles_custom_base"
  end

  def down
    remove_check_constraint :zakat_profiles, name: "chk_zakat_profiles_methodology"
    remove_check_constraint :zakat_profiles, name: "chk_zakat_profiles_custom_base"
    add_check_constraint :zakat_profiles,
                         "methodology IN ('hanafi','maliki','shafii','hanbali','custom')",
                         name: "chk_zakat_profiles_methodology"
    add_check_constraint :zakat_profiles,
                         "custom_base_methodology IS NULL OR custom_base_methodology IN ('hanafi','maliki','shafii','hanbali')",
                         name: "chk_zakat_profiles_custom_base"
  end
end
