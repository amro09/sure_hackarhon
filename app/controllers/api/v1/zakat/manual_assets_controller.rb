# frozen_string_literal: true

# Wealth and debts the member enters by hand (gold at home, money owed to
# them, business stock, a debt to a friend). Always the member's own entries.
class Api::V1::Zakat::ManualAssetsController < Api::V1::Zakat::BaseController
  before_action :require_zakat_write!, only: %i[create update destroy]
  before_action :require_manual_asset_body!, only: %i[create update]
  before_action :set_manual_asset, only: %i[show update destroy]

  def index
    render_json({ manual_assets: zakat_profile.manual_assets.ordered.map { |asset| manual_asset_json(asset) } })
  end

  def show
    render_json(manual_asset_json(@manual_asset))
  end

  def create
    manual_asset = zakat_profile.manual_assets.build(manual_asset_params)
    manual_asset.currency = zakat_profile.currency if manual_asset.currency.blank?

    if manual_asset.save
      render_json(manual_asset_json(manual_asset), status: :created)
    else
      validation_failed(manual_asset)
    end
  end

  def update
    if @manual_asset.update(manual_asset_params)
      render_json(manual_asset_json(@manual_asset))
    else
      validation_failed(@manual_asset)
    end
  end

  def destroy
    @manual_asset.destroy!
    head :no_content
  end

  private
    def set_manual_asset
      @manual_asset = zakat_profile.manual_assets.find(params[:id])
    end

    def require_manual_asset_body!
      raise ActionController::ParameterMissing, :manual_asset unless params.require(:manual_asset).is_a?(ActionController::Parameters)
    end

    def manual_asset_params
      params.require(:manual_asset).permit(
        :name, :kind, :amount, :currency, :weight_grams, :purity, :usage, :collectability,
        :due_within_year_amount, :currently_due_amount, :acquired_on, :valued_on, :note
      )
    end

    def manual_asset_json(asset)
      {
        id: asset.id,
        name: asset.name,
        kind: asset.kind,
        liability: asset.liability?,
        amount: decimal(asset.amount),
        currency: asset.currency,
        weight_grams: decimal(asset.weight_grams),
        purity: decimal(asset.purity),
        usage: asset.usage,
        collectability: asset.collectability,
        due_within_year_amount: decimal(asset.due_within_year_amount),
        currently_due_amount: decimal(asset.currently_due_amount),
        acquired_on: asset.acquired_on,
        valued_on: asset.valued_on,
        note: asset.note,
        created_at: asset.created_at,
        updated_at: asset.updated_at
      }
    end
end
