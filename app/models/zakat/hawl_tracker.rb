# The member's current Hawl: when it started (the end of their last saved
# yearly record, else the date in their settings), when it ends (the same
# Hijri day and month one Hijri year later), how many days are left, and its
# status. It also reads the member's account balances over the Hawl to chart
# Zakatable money against today's Nisab, and to suggest a start date.
#
# Every past day is valued with that day's balance, that day's exchange rate
# and that day's Nisab (Zakat::RateHistory: the latest observation on or
# before the day, within the staleness limit). A day with no balance, rate or
# price is unknown: it neither breaks nor confirms a Hawl. Shares are today's
# (the app keeps no history of them), and manual entries have no history
# beyond their acquisition date.
class Zakat::HawlTracker
  # Categories whose daily balances stand for money in the series.
  MONEY_CATEGORIES = %i[cash stocks crypto gold_investment].freeze
  SUGGESTION_LOOKBACK = 3.years

  # Manual categories counted, at today's value from their acquisition date,
  # in the continuity scan (manual entries have no balance history).
  MANUAL_SCAN_CATEGORIES = %i[cash gold silver stocks investment business_inventory].freeze

  Point = Data.define(:date, :wealth, :nisab)

  # The nisab_continuity rule applied to the Hawl so far, day by day.
  # start_on: the Hawl start; effective_start_on: where the Hawl stands after
  # any break (nil while wealth is still below Nisab); broken_on: the last day
  # that broke it; known_from: the first day every counted account has a
  # balance (days before it are unknown, never zero); estimated: the start
  # could not be checked from the first day (history before it is unknown);
  # approximation: some days had no price or rate and were skipped;
  # completed: [[start, anniversary, censored], ...] for every Hawl completed
  # on or before +through+, oldest first (a new Hawl starts on each
  # anniversary); censored (there and for the running Hawl): its chain began
  # on the first known day with no break seen since, so an earlier start, and
  # earlier anniversaries, cannot be ruled out.
  Continuity = Data.define(:rule, :start_on, :through, :effective_start_on, :broken_on, :known_from,
                           :estimated, :approximation, :manual_included, :completed, :censored, :unknown_days, :known_days) do
    def initialize(rule:, start_on:, through:, effective_start_on:, broken_on:, known_from:, estimated:, approximation:,
                   manual_included:, completed: [], censored: false, unknown_days: 0, known_days: 0)
      super
    end

    def broken? = !broken_on.nil?
    def running? = !effective_start_on.nil?
    def last_completed = completed.last

    def completes_on
      effective_start_on && Zakat::HijriDate.from_date(effective_start_on).next_year.to_date
    end

    def to_h
      { rule: rule, start_on: start_on, through: through, effective_start_on: effective_start_on, broken_on: broken_on,
        known_from: known_from, estimated: estimated, approximation: approximation, manual_included: manual_included,
        completes_on: completes_on, completed: completed, censored: censored, unknown_days: unknown_days, known_days: known_days }
    end
  end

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

  # The status to show: :due only when the Hawl's continuity could be
  # checked; :due_unverified when the period has ended but part of the
  # history is unknown, so the completion is an estimate (F-APP-07).
  def display_status
    return status unless status == :due

    continuity&.estimated ? :due_unverified : :due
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
  # each week's own Nisab beside it (nil where no price was observed). Empty
  # when the Hawl has not started.
  def series
    return [] unless started?

    @series ||= begin
      last = [ today, end_on ].min
      dates = sample_dates(start_on, last)
      nisabs, _ = daily_nisab(dates, profile.nisab_basis.to_s)
      totals = totals_on(dates)
      dates.filter_map { |date| totals[date] && Point.new(date: date, wealth: totals[date], nisab: nisabs[date]) }
    end
  end

  # The first day of the latest stretch at or above each day's own Nisab,
  # within the last three years of balances. An estimate, never applied
  # without the member's say.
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

  # The Nisab on one past or present day, from that day's observation.
  def nisab_on(date, basis: profile.nisab_basis)
    daily_nisab([ date ], basis.to_s).first&.fetch(date)
  end

  # The nisab_continuity rule over the Hawl so far (ALG-HAWL-01/02 in the
  # research). continuous: a known day whose included total is below that
  # day's Nisab breaks the Hawl, and a new one starts on the next day at or
  # above Nisab. start_and_end (Hanafi): only the start and the end count, but
  # a total of zero ends the Hawl. Unknown days (before an account's first
  # balance) neither break nor confirm it. nil when there is nothing to check:
  # no rule, no start, no price, or no counted account or manual entry.
  def continuity(rule: profile.resolved_rules["nisab_continuity"], start_on: self.start_on, basis: profile.nisab_basis)
    return nil if rule.blank? || start_on.nil?

    through = today
    return nil if through < start_on

    @continuity ||= {}
    @continuity[[ rule, start_on, basis.to_s ]] ||= scan_continuity(rule.to_s, start_on, through, basis.to_s)
  end

  def chart_payload
    {
      granularity: "week",
      currency: profile.currency,
      series: [
        { name: I18n.t("zakat.hawls.chart.wealth"), color: "var(--color-info)", values: series.map { |p| chart_value(p.date, p.wealth) } },
        { name: I18n.t("zakat.hawls.chart.nisab"), color: "var(--color-warning)", values: series.select(&:nisab).map { |p| chart_value(p.date, p.nisab) } }
      ]
    }
  end

  private
    # One pass over the days from the start to +through+. The first known day
    # must itself be at or above Nisab (the opening condition, under both
    # rules); otherwise the Hawl starts on the first later day that is. A Hawl
    # completes on its Hijri anniversary when that day is at or above Nisab,
    # and the next one starts the same day; it breaks on a day below Nisab
    # (continuous) or a day the total is zero or less (start_and_end), and the
    # closing day below Nisab ends it under both rules. Unknown days are skipped.
    def scan_continuity(rule, start_on, through, basis)
      dates = (start_on..through).to_a
      manual = manual_scan_items
      return nil if money_accounts.empty? && manual.empty?

      nisabs, _ = daily_nisab(dates, basis)
      return nil if nisabs.nil?

      totals = totals_on(dates)
      known_from = coverage_start
      effective = nil
      broken_on = nil
      completed = []
      first_known = nil
      censored = false
      unknown = 0
      known = 0

      dates.each do |date|
        next if known_from && date < known_from

        nisab = nisabs[date]
        total = totals[date]
        if nisab.nil? || total.nil?
          unknown += 1
          # An anniversary on an unknown day: the Hawl may have completed, but
          # the closing condition cannot be checked, so the completion is
          # recorded as unverified and the next Hawl starts that day.
          if effective && date == anniversary_of(effective)
            completed << [ effective, date, true ]
            effective = date
          end
          next
        end
        total += manual.sum(BigDecimal(0)) { |item| item.acquired_on.nil? || item.acquired_on <= date ? item.value : 0 }
        opening = first_known.nil?
        first_known ||= date

        known += 1
        if effective.nil?
          if total >= nisab && opening && unknown.positive?
            # The days before the first known one are unknown (no price or
            # balance): the Hawl is presumed to have run from its start, but
            # unverified, so the result is an estimate. Anniversaries that fell
            # in the unknown stretch are recorded as unverified completions.
            effective = [ known_from, start_on ].compact.max
            while (ends = anniversary_of(effective)) <= date
              completed << [ effective, ends, true ]
              effective = ends
            end
            censored = true
          elsif total >= nisab
            effective = date
            censored = opening && known_from.present? && known_from >= start_on
          elsif opening
            broken_on = date
          end
        elsif date == anniversary_of(effective)
          if total >= nisab
            completed << [ effective, date, censored ]
            effective = date
          else
            broken_on = date
            effective = nil
            censored = false
          end
        elsif (rule == "start_and_end" && !total.positive?) || (rule == "continuous" && total < nisab)
          broken_on = date
          effective = nil
          censored = false
        end
      end

      Continuity.new(
        rule: rule, start_on: start_on, through: through, effective_start_on: effective, broken_on: broken_on,
        known_from: known_from, estimated: censored || completed.last&.last == true,
        approximation: unknown.positive?, manual_included: manual.any?, completed: completed,
        censored: censored, unknown_days: unknown, known_days: known
      )
    end

    def anniversary_of(date)
      @anniversaries ||= {}
      @anniversaries[date] ||= Zakat::HijriDate.from_date(date).next_year.to_date
    end

    # The first day every counted money account has a balance row; nil when
    # no account counts (manual entries only). An account with no rows at all
    # leaves every day unknown.
    def coverage_start
      return nil if money_accounts.empty?

      firsts = Balance.where(account_id: money_accounts.keys).group(:account_id).minimum(:date)
      firsts.size < money_accounts.size ? today.next_day : firsts.values.max
    end

    # Manual entries that hold money or metal by value, counted at today's
    # value from their acquisition date (from the start when unknown).
    def manual_scan_items
      @manual_scan_items ||= collector.items.select do |item|
        item.manual? && item.category.in?(MANUAL_SCAN_CATEGORIES) && !item.value.nil? &&
          item.treatment != "exclude" && item.usage != "personal_jewelry"
      end
    end

    # Each day's Nisab from that day's XAU/XAG observation (Zakat::RateHistory:
    # direct, inverse or through USD; on or before the day, within the
    # staleness limit). A day with no such observation has no Nisab (nil):
    # it is unknown, never priced at today's rate. Returns [nisabs, any_unknown].
    def daily_nisab(dates, basis)
      return [ {}, false ] if dates.empty?

      grams = profile.rulebook.nisab_grams(basis)
      code = Zakat::MetalPrices::METALS.fetch(basis.to_sym)
      history = Zakat::RateHistory.new(from: code, to: profile.currency, through: dates.max)
      nisabs = dates.index_with do |date|
        observation = history.on(date)
        observation ? observation.rate / Zakat::TROY_OUNCE_GRAMS * grams : day_price_fallback(date, basis, grams)
      end
      [ nisabs, nisabs.value?(nil) ]
    end

    # The assessment-date lookup (provider or the member's dated manual price)
    # for the one day it is valid on: today. Past days rely on stored rows.
    def day_price_fallback(date, basis, grams)
      return nil unless date == today

      price = profile.metal_prices(date: date)[basis]
      price.missing? ? nil : price.per_gram * grams
    end

    # The start of the latest stretch, within the look-back, in which every
    # known day was at or above that day's own Nisab. Unknown days (no
    # balance, rate or price) are skipped; nil when today itself is unknown or
    # below Nisab.
    def compute_suggested_start
      from = [ earliest_balance_date, today - SUGGESTION_LOOKBACK ].compact.max
      return nil if earliest_balance_date.nil? || from > today

      dates = (from..today).to_a
      nisabs, _ = daily_nisab(dates, profile.nisab_basis.to_s)
      totals = totals_on(dates)
      known = dates.select { |date| nisabs[date] && totals[date] }
      return nil unless known.last == today && totals[today] >= nisabs[today]

      start = today
      known.reverse_each do |date|
        break if totals[date] < nisabs[date]

        start = date
      end
      start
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

    # { account id => share } for money accounts the member counts.
    def money_accounts
      @money_accounts ||= collector.items.each_with_object({}) do |item, result|
        next unless item.automatic? && item.asset? && item.category.in?(MONEY_CATEGORIES)
        next if item.share.to_d.zero? || item.treatment == "exclude"

        result[item.account_id] = item.share
      end
    end

    def earliest_balance_date
      return nil if money_accounts.empty?

      Balance.where(account_id: money_accounts.keys).minimum(:date)
    end

    # The total Zakatable money on each date: each account's latest balance
    # on or before the date (a negative balance counts as zero here; debts are
    # applied at the assessment, under the debt rule), times the share,
    # converted at that date's rate. nil for a date on which a counted
    # account has a balance but no usable rate.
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
        share = money_accounts.fetch(account_id)
        history = Zakat::RateHistory.new(from: currencies[account_id], to: profile.currency, through: sorted.last)
        index = -1
        sorted.each do |date|
          index += 1 while index + 1 < account_rows.size && account_rows[index + 1][1] <= date
          next if index.negative? || totals[date].nil?

          rate = history.on(date)&.rate || fallback_rate(currencies[account_id], date)
          if rate.nil?
            totals[date] = nil
            next
          end
          totals[date] += [ account_rows[index][3].to_d, BigDecimal(0) ].max * share * rate
        end
      end
      totals
    end

    # The app's own conversion for the one day it may fetch (the assessment day).
    def fallback_rate(currency, date)
      return nil unless date == today

      @fallback_rates ||= {}
      return @fallback_rates[currency] if @fallback_rates.key?(currency)

      @fallback_rates[currency] = begin
        Money.new(1, currency).exchange_to(profile.currency, date: date).amount.to_d
      rescue Money::ConversionError
        nil
      end
    end
end
