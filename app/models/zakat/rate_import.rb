require "csv"

# Imports dated price/rate observations (a CSV of date,value[,source]) into
# exchange_rates, the table Zakat::RateHistory reads. Metals are stored per
# troy ounce, as the providers store them; +unit: :per_gram+ converts.
#
# Every row is checked: a parseable date no later than today, a positive
# valid rate. Rejected rows are reported, never fixed up. Nothing is
# interpolated: a day without a row stays without a row (the Hawl scan treats
# it as unknown once older than the staleness limit). Existing rows for the
# same pair and date are replaced (counted as +replaced+).
class Zakat::RateImport
  UNITS = %i[per_ounce per_gram rate].freeze
  Result = Data.define(:from, :to, :inserted, :replaced, :rejected, :first_date, :last_date)

  def self.from_csv(path, from:, to:, unit:, today: Date.current)
    rows = CSV.read(path, headers: true).map { |row| [ row["date"], row["value"] ] }
    new(from: from, to: to, unit: unit, rows: rows, today: today)
  end

  def initialize(from:, to:, unit:, rows:, today: Date.current)
    @from = from.to_s.upcase
    @to = to.to_s.upcase
    @unit = unit.to_sym
    raise ArgumentError, "unit must be one of #{UNITS.join(', ')}" unless UNITS.include?(@unit)
    raise ArgumentError, "from and to must be 3-letter codes" unless [ @from, @to ].all? { |code| code.match?(/\A[A-Z]{3}\z/) }

    @rows = rows
    @today = today
  end

  def call
    rejected = []
    accepted = {}
    @rows.each_with_index do |(raw_date, raw_value), index|
      date = Date.iso8601(raw_date.to_s) rescue nil
      value = BigDecimal(raw_value.to_s) rescue nil
      reason = if date.nil? then :bad_date
      elsif date > @today then :future_date
      elsif value.nil? || !value.positive? then :bad_value
      end
      if reason
        rejected << { line: index + 1, date: raw_date, reason: reason }
        next
      end

      rate = @unit == :per_gram ? value * Zakat::TROY_OUNCE_GRAMS : value
      unless ExchangeRate.valid_rate?(rate)
        rejected << { line: index + 1, date: raw_date, reason: :invalid_rate }
        next
      end
      accepted[date] = rate
    end

    existing = ExchangeRate.where(from_currency: @from, to_currency: @to, date: accepted.keys).count
    if accepted.any?
      now = Time.current
      ExchangeRate.upsert_all(
        accepted.map { |date, rate| { from_currency: @from, to_currency: @to, date: date, rate: rate, created_at: now, updated_at: now } },
        unique_by: %i[from_currency to_currency date]
      )
    end

    Result.new(from: @from, to: @to, inserted: accepted.size - existing, replaced: existing, rejected: rejected,
               first_date: accepted.keys.min, last_date: accepted.keys.max)
  end
end
