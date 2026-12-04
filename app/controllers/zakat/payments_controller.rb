# Zakat the member records as paid. Record only: the app moves no money.
# Always scoped to the member's own profile.
class Zakat::PaymentsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def index
    @calculations = zakat_profile.calculations.latest_first.includes(:payments)
    @payments = zakat_profile.payments.latest_first.includes(:calculation, linked_transaction: :entry)
    @hawl = zakat_profile.hawl_tracker
    @advance_totals = advance_totals
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end

  def new
    calculation = zakat_profile.calculations.find_by(id: params[:calculation_id])
    @payment = zakat_profile.payments.build(
      calculation: calculation,
      currency: calculation&.currency || zakat_profile.currency,
      paid_on: Date.current,
      amount: calculation && calculation.remaining_money.amount.positive? ? calculation.remaining_money.amount : nil
    )
    @transaction_candidates = transaction_candidates
  end

  def create
    @payment = zakat_profile.payments.build(payment_params)
    @payment.calculation = zakat_profile.calculations.find_by(id: params.dig(:zakat_payment, :calculation_id)) if params.dig(:zakat_payment, :calculation_id).present?

    if @payment.save
      redirect_to zakat_payments_path, notice: t(".created")
    else
      @transaction_candidates = transaction_candidates
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    zakat_profile.payments.find(params[:id]).destroy!
    redirect_to zakat_payments_path, notice: t(".destroyed")
  end

  private
    def payment_params
      params.require(:zakat_payment).permit(:amount, :currency, :paid_on, :beneficiary, :beneficiary_category, :transaction_id, :note)
    end

    def transaction_candidates
      Zakat::Payment.transaction_candidates_for(zakat_profile).to_a
    end

    # Payments not tied to a yearly record since the current Hawl began, per
    # currency: what the member may have paid in advance.
    def advance_totals
      return [] unless @hawl.started?

      zakat_profile.payments.where(calculation_id: nil, paid_on: @hawl.start_on..)
                   .group(:currency).sum(:amount)
                   .map { |currency, amount| Money.new(amount, currency) }
    end
end
