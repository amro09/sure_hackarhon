# frozen_string_literal: true

# Read-only access to the member's saved yearly Zakat records. A record is
# saved from the web app once its Hawl has ended; it is never changed here.
class Api::V1::Zakat::CalculationsController < Api::V1::Zakat::BaseController
  def index
    calculations = zakat_profile.calculations.latest_first.includes(:payments)
    render_json({ calculations: calculations.map { |calculation| calculation_json(calculation) } })
  end

  def show
    calculation = zakat_profile.calculations.includes(:payments).find(params[:id])
    render_json(calculation_json(calculation, detail: true))
  end

  private
    def calculation_json(calculation, detail: false)
      json = {
        id: calculation.id,
        hawl_start_on: calculation.hawl_start_on,
        hawl_end_on: calculation.hawl_end_on,
        hijri_label: calculation.hijri_label,
        methodology: calculation.methodology,
        rulebook_version: calculation.rulebook_version,
        nisab_basis: calculation.nisab_basis,
        currency: calculation.currency,
        gold_price_per_gram: decimal(calculation.gold_price_per_gram),
        silver_price_per_gram: decimal(calculation.silver_price_per_gram),
        price_source: calculation.price_source,
        prices_on: calculation.prices_on,
        nisab_amount: decimal(calculation.nisab_amount),
        total_assets: decimal(calculation.total_assets),
        total_deductions: decimal(calculation.total_deductions),
        net_wealth: decimal(calculation.net_wealth),
        rate: decimal(calculation.rate),
        zakat_due: decimal(calculation.zakat_due),
        paid: decimal(calculation.paid_amount),
        remaining: decimal(calculation.remaining_money.amount),
        fully_paid: calculation.fully_paid?,
        created_at: calculation.created_at,
        updated_at: calculation.updated_at
      }
      return json unless detail

      json.merge(
        rules: calculation.rules,
        breakdown: calculation.breakdown,
        steps: calculation.calculation_steps,
        prices: calculation.saved_prices
      )
    end
end
