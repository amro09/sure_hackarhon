# The member's per-profile switch for the "Contemporary estimate (NZF
# draft, not approved)" demo mode. Only this action changes it, and only
# while crypto handling is enabled; the profile form never accepts it.
class Zakat::CryptoModesController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def update
    raise ActiveRecord::RecordNotFound unless Zakat::CryptoPolicy.enabled?

    demo = ActiveModel::Type::Boolean.new.cast(params[:demo]) == true
    zakat_profile.update!(crypto_demo_mode: demo)
    redirect_to zakat_assets_path, notice: t(demo ? ".demo_on" : ".demo_off")
  end
end
