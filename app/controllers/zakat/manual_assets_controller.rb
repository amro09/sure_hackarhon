# Wealth and debts the member enters by hand. Always looked up on the
# member's own profile, so another member's entries are never reachable.
class Zakat::ManualAssetsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!
  before_action :set_manual_asset, only: %i[edit update destroy]

  def new
    kind = params[:kind].presence_in(Zakat::ManualAsset::KINDS) || "cash"
    @manual_asset = zakat_profile.manual_assets.build(kind: kind, currency: zakat_profile.currency, valued_on: Date.current)
  end

  def create
    @manual_asset = zakat_profile.manual_assets.build(manual_asset_params)

    if @manual_asset.save
      redirect_to zakat_assets_path, notice: t(".created", name: @manual_asset.name)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @manual_asset.update(manual_asset_params)
      redirect_to zakat_assets_path, notice: t(".updated", name: @manual_asset.name)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @manual_asset.destroy!
    redirect_to zakat_assets_path, notice: t(".destroyed", name: @manual_asset.name)
  end

  private
    def set_manual_asset
      @manual_asset = zakat_profile.manual_assets.find(params[:id])
    end

    def manual_asset_params
      params.require(:zakat_manual_asset).permit(
        :name, :kind, :amount, :currency, :weight_grams, :purity, :usage, :collectability,
        :due_within_year_amount, :currently_due_amount, :acquired_on, :valued_on, :note
      )
    end
end
