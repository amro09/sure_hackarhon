# The member's current Hawl: when it started (the end of their last saved
# yearly record, else the date in their settings), when it ends (the same
# Hijri day and month one Hijri year later), how many days are left, and its
# status. It also reads the member's account balances over the Hawl to chart
# Zakatable money against today's Nisab, and to suggest a start date.
#
# The series and the suggestion are estimates: they use today's share,
# today's exchange rates and today's Nisab for every past date, and only
# account balances (manual entries have no history).
class Zakat::HawlTracker
  # Categories whose daily balances stand for money in the series.
  MONEY_CATEGORIES = %i[cash stocks crypto gold_investment].freeze
  SUGGESTION_LOOKBACK = 3.years

  Point = Data.define(:date, :wealth, :nisab)

  attr_reader :profile, :today

  def initialize(profile, today: Date.current)
    @profile = profile
    @today = today
  end

  def last_calculation
    @last_calculation ||= profile.calculations.latest_first.first
  end

  def start_on
    @start_on ||= last_calculation&.hawl_end_on || profile.hawl_start_on
  end

  def end_on
    return nil unless start_on

    @end_on ||= Zakat::HijriDate.from_date(start_on).next_year.to_date
  end

  def start_hijri
    start_on && Zakat::HijriDate.from_date(start_on)
  end

  def end_hijri
    end_on && Zakat::HijriDate.from_date(end_on)
  end

  def started?
    start_on.present?
  end

  # :not_started (no start date), :in_progress, or :due (the Hawl has ended
  # and no yearly record has been saved for it).
  def status
    return :not_started unless started?
    return :in_progress if today < end_on

    :due
  end

  def days_left
    return nil unless started?

    [ (end_on - today).to_i, 0 ].max
  end

  def days_total
    end_on && (end_on - start_on).to_i
  end

  def progress
    return 0 unless started? && days_total.positive?

    (((today - start_on).to_i.clamp(0, days_total)).to_f / days_total).round(4)
  end

  # Zakatable money from account balances, weekly over the Hawl so far, with
  # today's Nisab beside it. Empty when the Hawl has not started.
  def series
    return [] unless started?

    @series ||= begin
      nisab = current_nisab
      last = [ today, end_on ].min
      dates = sample_dates(start_on, last)
      totals = totals_on(dates)
      dates.map { |date| Point.new(date: date, wealth: totals[date], nisab: nisab) }
    end
  end

  # The first day of the latest stretch at or above today's Nisab, within the
  # last three years of balances. An estimate, never applied without the
  # member's say.
  def suggested_start_on
    return @suggested_start_on if defined?(@suggested_start_on)

    @suggested_start_on = compute_suggested_start
  end

  # When the member's choice is that wealth must stay above Nisab for the
  # whole Hawl, the first date in the series it fell below. A question the
  # rulebook does not cover, so it is only an alert.
  def dipped_below_nisab_on
    return nil unless profile.scholar_choice(:nisab_during_hawl) == "whole_hawl"

    series.find { |point| point.nisab && point.wealth < point.nisab }&.date
  end

  def current_nisab
    @current_nisab ||= begin
      price = profile.metal_prices(date: today)[profile.nisab_basis]
      price.missing? ? nil : price.per_gram * profile.rulebook.nisab_grams(profile.nisab_basis)
    end
  end

  def chart_payload
    {
      granularity: "week",
      currency: profile.currency,
      series: [
        { name: I18n.t("zakat.hawls.chart.wealth"), color: "var(--color-info)", values: series.map { |p| chart_value(p.date, p.wealth) } },
        { name: I18n.t("zakat.hawls.chart.nisab"), color: "var(--color-warning)", values: series.map { |p| chart_value(p.date, p.nisab || 0) } }
      ]
    }
  end

  private
    def compute_suggested_start
      nisab = current_nisab
      from = [ earliest_balance_date, today - SUGGESTION_LOOKBACK ].compact.max
      return nil if nisab.nil? || earliest_balance_date.nil? || from > today

      dates = (from..today).to_a
      totals = totals_on(dates)
      above = dates.map { |date| totals[date] >= nisab }
      return nil unless above.last

      last_below = above.rindex(false)
      last_below ? dates[last_below + 1] : dates.first
    end

    def chart_value(date, value)
      { date: date.iso8601, label: I18n.l(date, format: :long), short_label: I18n.l(date, format: :short), value: value.to_f }
    end

    def sample_dates(from, to)
      return [ from ] if to <= from

      dates = (from..to).step(7).to_a
      dates << to unless dates.last == to
      dates
    end

    def collector
      @collector ||= Zakat::AssetCollector.new(profile, date: today, hawl_start: start_on)
    end

    # { account id => [share, rate to the profile currency] } for money
    # accounts the member counts, with today's share and rate.
    def money_accounts
      @money_accounts ||= collector.items.each_with_object({}) do |item, result|
        next unless item.automatic? && item.category.in?(MONEY_CATEGORIES)
        next if item.share.to_d.zero? || item.treatment == "exclude" || item.value.nil?

        original = item.original.amount.to_d
        rate = original.zero? ? BigDecimal(1) : (item.value / (original * item.share))
        result[item.account_id] = [ item.share, rate ]
      end
    end

    def earliest_balance_date
      return nil if money_accounts.empty?

      Balance.where(account_id: money_accounts.keys).minimum(:date)
    end

    # The total Zakatable money on each date: each account's latest balance
    # on or before the date, in the account's currency, scaled and converted.
    # One pass per account over its rows and the sorted dates.
    def totals_on(dates)
      totals = dates.index_with { BigDecimal(0) }
      return totals if money_accounts.empty? || dates.empty?

      sorted = dates.sort
      currencies = Account.where(id: money_accounts.keys).pluck(:id, :currency).to_h
      rows = Balance.where(account_id: currencies.keys, date: ..sorted.last)
                    .order(:date)
                    .pluck(:account_id, :date, :currency, :end_balance)
                    .select { |account_id, _date, currency, _balance| currencies[account_id] == currency }
                    .group_by(&:first)

      rows.each do |account_id, account_rows|
        share, rate = money_accounts.fetch(account_id)
        index = -1
        sorted.each do |date|
          index += 1 while index + 1 < account_rows.size && account_rows[index + 1][1] <= date
          next if index.negative?

          totals[date] += account_rows[index][3].to_d * share * rate
        end
      end
      totals
    end
end
