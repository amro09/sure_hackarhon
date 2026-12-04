# frozen_string_literal: true

# Zakat payments the member records. Record only: the app moves no money.
class Api::V1::Zakat::PaymentsController < Api::V1::Zakat::BaseController
  before_action :require_zakat_write!, only: :create
  before_action :read_filters, only: :index
  before_action :read_references, only: :create

  def index
    payments = zakat_profile.payments.latest_first
    payments = payments.where(calculation_id: @calculation_id) if @calculation_id
    total_count = payments.count
    page = safe_page_param
    per_page = safe_per_page_param

    render_json({
      payments: payments.offset((page - 1) * per_page).limit(per_page).map { |payment| payment_json(payment) },
      pagination: { page: page, per_page: per_page, total_count: total_count, total_pages: (total_count.to_f / per_page).ceil }
    })
  end

  def create
    payment = zakat_profile.payments.build(payment_params)
    payment.calculation = @calculation
    # A payment taken from a transaction gets its currency from it when the
    # amount is left out too (see Zakat::Payment#fill_from_transaction).
    payment.currency = @calculation&.currency || zakat_profile.currency if payment.currency.blank? && payment.amount.present?

    if payment.save
      render_json(payment_json(payment), status: :created)
    else
      validation_failed(payment)
    end
  end

  private
    def read_filters
      @calculation_id = uuid_filter_param(:calculation_id)
    end

    # The yearly record and transaction must be ids; the record must be one of
    # the member's own (any other id is a 404, never another member's record).
    # The model checks the transaction is visible to the member.
    def read_references
      raise ActionController::ParameterMissing, :payment unless params.require(:payment).is_a?(ActionController::Parameters)

      calculation_id = payment_uuid_param(:calculation_id)
      payment_uuid_param(:transaction_id)
      @calculation = zakat_profile.calculations.find(calculation_id) if calculation_id
    end

    def payment_uuid_param(key)
      read_filter(key, "must be a valid UUID", within: :payment) { |raw| raw if valid_uuid?(raw) }
    end

    def payment_params
      params.require(:payment).permit(:amount, :currency, :paid_on, :beneficiary, :beneficiary_category, :transaction_id, :note)
    end

    def payment_json(payment)
      {
        id: payment.id,
        calculation_id: payment.calculation_id,
        transaction_id: payment.transaction_id,
        amount: decimal(payment.amount),
        currency: payment.currency,
        paid_on: payment.paid_on,
        beneficiary: payment.beneficiary,
        beneficiary_category: payment.beneficiary_category,
        note: payment.note,
        created_at: payment.created_at,
        updated_at: payment.updated_at
      }
    end
end
