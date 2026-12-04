# One member's Zakat treatment of one account they can access. The account is
# found only among the signed-in member's accessible accounts, and the setting
# only on their own profile.
class Zakat::AccountSettingsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!
  before_action :set_setting

  def edit
  end

  def update
    @setting.assign_attributes(setting_params)

    if @setting.save
      redirect_to zakat_assets_path, notice: t(".updated", name: @account.name)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def set_setting
      @account = zakat_profile.accessible_accounts.find(params[:account_id])
      @setting = zakat_profile.account_settings.find_or_initialize_by(account: @account)
      @claimed_by_others = Zakat::AccountSetting.claimed_by_others(@account, except_profile: zakat_profile)
    end

    def setting_params
      permitted = params.require(:zakat_account_setting).permit(:treatment, :intent, :ownership_percent, :due_within_year_amount, :currently_due_amount)
      permitted[:due_within_year_amount] = permitted[:due_within_year_amount].presence
      permitted[:currently_due_amount] = permitted[:currently_due_amount].presence if permitted.key?(:currently_due_amount)
      permitted
    end
end
