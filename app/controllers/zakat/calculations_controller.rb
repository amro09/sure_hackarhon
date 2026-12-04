# The member's saved yearly records: history (with CSV export), the annual
# report (HTML, print view and PDF), saving the record for a completed Hawl,
# and deleting one saved by mistake.
class Zakat::CalculationsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!
  before_action :set_calculation, only: %i[show print destroy]

  def index
    @calculations = zakat_profile.calculations.latest_first.includes(:payments)

    respond_to do |format|
      format.html { @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ]) }
      format.csv do
        send_data Zakat::HistoryCsv.new(@calculations).to_csv,
                  filename: "zakat-history-#{Date.current.iso8601}.csv", type: "text/csv"
      end
    end
  end

  def show
    @previous = @calculation.previous

    respond_to do |format|
      format.html { @breadcrumbs = zakat_breadcrumbs([ t("zakat.calculations.index.title"), zakat_calculations_path ], [ @calculation.hijri_label, nil ]) }
      format.pdf do
        send_data Zakat::ReportPdf.new(@calculation, previous: @previous).render,
                  filename: "zakat-#{@calculation.hawl_end_on.iso8601}.pdf", type: "application/pdf", disposition: "attachment"
      end
    end
  end

  def print
    @previous = @calculation.previous
    render layout: "print"
  end

  def create
    record = Zakat::YearlyRecord.new(zakat_profile)

    if record.saveable?
      calculation = record.save!
      redirect_to zakat_calculation_path(calculation), notice: t(".created")
    else
      redirect_to zakat_calculator_path, alert: t("zakat.calculations.blockers.#{record.blockers.first}")
    end
  rescue ActiveRecord::RecordNotUnique, ActiveRecord::RecordInvalid
    redirect_to zakat_calculations_path, alert: t(".already_saved")
  end

  def destroy
    @calculation.destroy!
    redirect_to zakat_calculations_path, notice: t(".destroyed")
  end

  private
    def set_calculation
      @calculation = zakat_profile.calculations.find(params[:id])
    end
end
