# Stored exchange-rate rows (fiat pairs, and XAU/XAG per troy ounce) resolved
# as of a date: the latest observation on or before the date, never a later
# one, and never one older than the staleness limit. The one place the Zakat
# code turns stored rates into a historical value, so the Hawl scan, the
# suggested start and the assessment all select observations the same way.
#
# A pair with no direct rows is read through its inverse, then through USD
# (FROM/USD and USD/TO, each fresh on its own). Rows are read once, up to
# +through+; nothing is fetched from a provider here.
class Zakat::RateHistory
  DEFAULT_MAX_AGE_DAYS = 7
  PIVOT = "USD".freeze

  # +rate+ converts one unit of +from+ into +to+. +observed_on+ is the oldest
  # stored date the value rests on; +via+ is :identity, :direct, :inverse or :usd.
  Observation = Data.define(:from, :to, :requested_on, :observed_on, :rate, :via) do
    def age_days = (requested_on - observed_on).to_i
    def exact? = age_days.zero?
  end

  # The staleness limit in days, from ZAKAT_RATE_MAX_AGE_DAYS (default 7:
  # a weekend plus a run of market holidays). Older observations are unknown.
  def self.max_age_days
    value = ENV["ZAKAT_RATE_MAX_AGE_DAYS"].to_s
    value.match?(/\A\d+\z/) ? value.to_i : DEFAULT_MAX_AGE_DAYS
  end

  attr_reader :from, :to, :through, :max_age_days

  def initialize(from:, to:, through:, max_age_days: self.class.max_age_days)
    @from = from.to_s.upcase
    @to = to.to_s.upcase
    @through = through
    @max_age_days = max_age_days
  end

  # The observation for +date+, or nil when none is on or before it within the limit.
  def on(date)
    return Observation.new(from: from, to: to, requested_on: date, observed_on: date, rate: BigDecimal(1), via: :identity) if from == to
    return nil if date > through

    direct(date) || inverse(date) || through_pivot(date)
  end

  # { date => Observation or nil } for many dates.
  def series(dates)
    dates.index_with { |date| on(date) }
  end

  # The first stored date this pair can be read from (nil when there is none).
  def first_observed_on
    return nil if from == to

    direct_first = [ rows(from, to).first, rows(to, from).first ].compact.map(&:first).min
    return direct_first if direct_first

    legs = [ rows(from, PIVOT).first || rows(PIVOT, from).first, rows(PIVOT, to).first || rows(to, PIVOT).first ]
    legs.all? ? legs.map(&:first).max : nil
  end

  private
    def direct(date) = pair_on(from, to, date)

    def inverse(date)
      found = pair_on(to, from, date)
      found && found.with(from: from, to: to, rate: BigDecimal(1) / found.rate, via: :inverse)
    end

    def through_pivot(date)
      return nil if from == PIVOT || to == PIVOT

      first = pair_on(from, PIVOT, date) || pair_on(PIVOT, from, date)&.then { |o| o.with(rate: BigDecimal(1) / o.rate) }
      second = pair_on(PIVOT, to, date) || pair_on(to, PIVOT, date)&.then { |o| o.with(rate: BigDecimal(1) / o.rate) }
      return nil unless first && second

      Observation.new(from: from, to: to, requested_on: date, observed_on: [ first.observed_on, second.observed_on ].min,
                      rate: first.rate * second.rate, via: :usd)
    end

    # The stored base/quote row on or before +date+ and within the age limit.
    def pair_on(base, quote, date)
      list = rows(base, quote)
      index = list.bsearch_index { |row| row[0] > date }
      index = index.nil? ? list.size - 1 : index - 1
      return nil if index.negative?

      observed_on, rate = list[index]
      return nil if (date - observed_on).to_i > max_age_days

      Observation.new(from: base, to: quote, requested_on: date, observed_on: observed_on, rate: rate, via: :direct)
    end

    def rows(base, quote)
      @rows ||= {}
      @rows[[ base, quote ]] ||= ExchangeRate
        .where(from_currency: base, to_currency: quote, date: ..through)
        .where("exchange_rates.rate > 0")
        .order(:date)
        .pluck(:date, :rate)
        .filter_map { |day, rate| ExchangeRate.valid_rate?(rate) ? [ day, BigDecimal(rate.to_s) ] : nil }
    end
end
