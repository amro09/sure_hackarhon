# Crypto holdings the member enters by hand (Digital assets). Stored as
# manual Zakat entries of kind "crypto", always looked up on the member's own
# profile, so another member's holdings are never reachable. No keys, seed
# phrases or passwords are ever asked for.
class Zakat::CryptoHoldingsController < ApplicationController
  include ZakatScoped

  before_action :require_crypto_enabled!
  before_action :require_zakat_profile!
  before_action :set_holding, only: %i[edit update destroy]

  def new
    @holding = zakat_profile.manual_assets.build(
      kind: Zakat::ManualAsset::CRYPTO_KIND, currency: zakat_profile.currency, asset_class: "currency_like",
      holding_type: "spot", access_status: "accessible", purpose: "savings",
      price_currency: zakat_profile.currency, priced_on: Date.current
    )
  end

  def create
    @holding = zakat_profile.manual_assets.build(holding_params)

    if @holding.save
      redirect_to zakat_assets_path, notice: t(".created", name: @holding.name)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @holding.update(holding_params)
      redirect_to zakat_assets_path, notice: t(".updated", name: @holding.name)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @holding.destroy!
    redirect_to zakat_assets_path, notice: t(".destroyed", name: @holding.name)
  end

  private
    def require_crypto_enabled!
      raise ActiveRecord::RecordNotFound unless Zakat::CryptoPolicy.enabled?
    end

    def set_holding
      @holding = zakat_profile.manual_assets.crypto.find(params[:id])
    end

    def holding_params
      permitted = params.require(:zakat_manual_asset).permit(
        :name, :asset_id, :other_asset_id, :holding_ref, :asset_class, :holding_type, :quantity, :purpose,
        :ownership_percent, :access_status, :acquired_on, :unit_price, :price_currency, :priced_on, :price_source
      )
      other = permitted.delete(:other_asset_id)
      permitted[:asset_id] = other if permitted[:asset_id] == "other"
      permitted.merge(kind: Zakat::ManualAsset::CRYPTO_KIND, currency: zakat_profile.currency)
    end
end
