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

  # Manual categories counted, at today's value from their acquisition date,
  # in the continuity scan (manual entries have no balance history).
  MANUAL_SCAN_CATEGORIES = %i[cash gold silver stocks investment business_inventory].freeze

  Point = Data.define(:date, :wealth, :nisab)

  # The nisab_continuity rule applied to the Hawl so far, day by day.
  # start_on: the Hawl start; effective_start_on: where the Hawl stands after
  # any break (nil while wealth is still below Nisab); broken_on: the last day
  # that broke it; known_from: the first day every counted account has a
  # balance (days before it are unknown, never zero); estimated: the start
  # could not be checked from the first day; approximation: today's metal
  # price stood in for days with no stored rate.
  Continuity = Data.define(:rule, :start_on, :through, :effective_start_on, :broken_on, :known_from,
                           :estimated, :approximation, :manual_included) do
    def broken? = !broken_on.nil?
    def running? = !effective_start_on.nil?

    def completes_on
      effective_start_on && Zakat::HijriDate.from_date(effective_start_on).next_year.to_date
    end

    def to_h
      { rule: rule, start_on: start_on, through: through, effective_start_on: effective_start_on, broken_on: broken_on,
        known_from: known_from, estimated: estimated, approximation: approximation, manual_included: manual_included,
        completes_on: completes_on }
    end
  end

  attr_reader :profile, :today

  # +start_on+: count from this date instead of the member's Hawl start
  # (see #effective).
  def initialize(profile, today: Date.current, start_on: nil)
    @profile = profile
    @today = today
    @start_on = start_on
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

  # Days from the start to today, within 0..days_total.
  def days_elapsed
    return nil unless started?

    (today - start_on).to_i.clamp(0, days_total)
  end

  def progress
    return 0 unless started? && days_total.positive?

    (days_elapsed.to_f / days_total).round(4)
  end

  # The Hawl as it stands after the continuity scan, for display: self while
  # the Hawl is unbroken (or nothing could be checked), a tracker counting
  # from the scan's new effective start when the nisab_continuity rule broke
  # it, and nil while wealth is still below Nisab (no Hawl is running).
  # Pass the scan already computed for this Hawl to avoid scanning twice.
  def effective(continuity = self.continuity)
    return self unless started? && continuity&.broken?
    return nil unless continuity.running?

    self.class.new(profile, today: today, start_on: continuity.effective_start_on)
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

  # The nisab_continuity rule over the Hawl so far (ALG-HAWL-01/02 in the
  # research). continuous: a known day whose included total is below that
  # day's Nisab breaks the Hawl, and a new one starts on the next day at or
  # above Nisab. start_and_end (Hanafi): only the start and the end count, but
  # a total of zero ends the Hawl. Unknown days (before an account's first
  # balance) neither break nor confirm it. nil when there is nothing to check:
  # no rule, no start, no price, or no counted account or manual entry.
  def continuity(rule: profile.resolved_rules["nisab_continuity"], start_on: self.start_on, basis: profile.nisab_basis)
    return nil if rule.blank? || start_on.nil?

    through = [ today, Zakat::HijriDate.from_date(start_on).next_year.to_date ].min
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
        { name: I18n.t("zakat.hawls.chart.nisab"), color: "var(--color-warning)", values: series.map { |p| chart_value(p.date, p.nisab || 0) } }
      ]
    }
  end

  private
    def scan_continuity(rule, start_on, through, basis)
      dates = (start_on..through).to_a
      manual = manual_scan_items
      return nil if money_accounts.empty? && manual.empty?

      nisabs, approximation = daily_nisab(dates, basis)
      return nil if nisabs.nil?

      totals = totals_on(dates)
      known_from = coverage_start
      effective = start_on
      broken_on = nil

      dates.each do |date|
        next if known_from && date < known_from

        total = totals[date] + manual.sum(BigDecimal(0)) { |item| item.acquired_on.nil? || item.acquired_on <= date ? item.value : 0 }
        nisab = nisabs[date]
        if effective.nil?
          effective = date if total >= nisab
        elsif (rule == "start_and_end" && !total.positive?) || (rule == "continuous" && total < nisab)
          broken_on = date
          effective = nil
        end
      end

      Continuity.new(
        rule: rule, start_on: start_on, through: through, effective_start_on: effective, broken_on: broken_on,
        known_from: known_from, estimated: known_from.present? && known_from > start_on && (effective.nil? || effective <= known_from),
        approximation: approximation, manual_included: manual.any?
      )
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
        next counted_crypto?(item) && !item.value.nil? if item.crypto?

        item.manual? && item.category.in?(MANUAL_SCAN_CATEGORIES) && !item.value.nil? &&
          item.treatment != "exclude" && item.usage != "personal_jewelry"
      end
    end

    # A crypto holding counts in the scan only where it counts in the
    # calculation: an ELIGIBLE holding (CZ01/CZ02) in demo mode. Crypto
    # accounts (asset unknown) and anything for review never keep a Hawl
    # alive.
    def counted_crypto?(item)
      item.manual? && item.crypto.eligible? && profile.crypto_demo_mode
    end

    # Each day's Nisab from the stored XAU/XAG rate on or before it (carried
    # forward). Days with no stored rate use today's price, and the result is
    # flagged as an approximation. nil when there is no price at all.
    def daily_nisab(dates, basis)
      grams = profile.rulebook.nisab_grams(basis)
      code = Zakat::MetalPrices::METALS.fetch(basis.to_sym)
      rows = ExchangeRate.where(from_currency: code, to_currency: profile.currency, date: ..dates.last)
                         .order(:date).pluck(:date, :rate)
                         .select { |_date, rate| ExchangeRate.valid_rate?(rate) }
      current = profile.metal_prices(date: today)[basis]
      approximation = false
      index = -1

      nisabs = dates.index_with do |date|
        index += 1 while index + 1 < rows.size && rows[index + 1][0] <= date
        if index >= 0
          BigDecimal(rows[index][1].to_s) / Zakat::TROY_OUNCE_GRAMS * grams
        else
          return [ nil, true ] if current.missing?

          approximation = true
          current.per_gram * grams
        end
      end
      [ nisabs, approximation ]
    end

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
        next if item.crypto? # for review while crypto handling is on (Zakat::CryptoPolicy)
        next if item.share.to_d.zero? || item.treatment == "exclude" || item.value.nil?

        rate = rate_to_profile(item.original.currency.iso_code)
        next if rate.nil?

        result[item.account_id] = [ item.share, rate ]
      end
    end

    # Today's rate from a currency into the profile's; nil when there is
    # none (the account is then left out, never converted 1:1).
    def rate_to_profile(iso_code)
      collector.rates.find(from: iso_code, to: profile.currency, date: today)&.rate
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

          # An overdrawn day counts as zero, as today's balance does
          # (Zakat::AssetCollector.countable_balance).
          totals[date] += [ account_rows[index][3].to_d, BigDecimal(0) ].max * share * rate
        end
      end
      totals
    end
end
