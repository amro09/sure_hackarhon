require "csv"

# The member's saved yearly records as CSV: one row per Hawl, figures only.
class Zakat::HistoryCsv
  COLUMNS = %i[
    hawl_start_on hawl_end_on hijri_label methodology nisab_basis currency gold_price_per_gram silver_price_per_gram
    price_source prices_on nisab_amount total_assets total_deductions net_wealth rate zakat_due paid remaining rulebook_version
  ].freeze

  def initialize(calculations)
    @calculations = calculations
  end

  def to_csv
    CSV.generate do |csv|
      csv << COLUMNS.map { |column| I18n.t("zakat.calculations.csv.#{column}") }
      @calculations.each { |calculation| csv << row(calculation) }
    end
  end

  private
    def row(calculation)
      COLUMNS.map do |column|
        case column
        when :paid then calculation.paid_amount.to_d.round(2).to_s("F")
        when :remaining then calculation.remaining_money.amount.to_d.round(2).to_s("F")
        when :methodology then I18n.t("zakat.methodologies.#{calculation.methodology}")
        when :nisab_basis then I18n.t("zakat.nisab_bases.#{calculation.nisab_basis}")
        when :price_source then I18n.t("zakat.calculations.price_sources.#{calculation.price_source}", default: calculation.price_source)
        else
          value = calculation.public_send(column)
          value.is_a?(BigDecimal) ? value.to_s("F") : value.to_s
        end
      end
    end
end
