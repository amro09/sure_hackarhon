# Applies the member's resolved rules to their Zakat items, line by line, and
# returns the result: every line's inclusion, counted amount, the rule that
# decided it and a reason; the steps from total assets to the amount due; and
# what is still missing. It never assumes an asset is Zakatable, and it never
# writes anything (the exchange-rate lookups it triggers keep their own cache).
#
# Overrides, for the simulator: rules: (a full rule set), nisab_basis:,
# prices: { gold:, silver: } per gram, item_values: { item key => value },
# extra_items: [Zakat::AssetCollector::Item], scholar_choices:.
#
# The result contract (one status, and only the amounts that status allows):
#   :due                  Nisab and Hawl met: zakat_due is the amount.
#   :below_nisab          the evidence shows wealth below Nisab: zakat_due 0.
#   :hawl_not_completed   no anniversary reached yet: zakat_due nil;
#                         projected_zakat_due says what a complete Hawl would owe.
#   :insufficient_history the anniversary rests on a start the history cannot
#                         confirm: zakat_due nil; estimated_zakat_due.
#   :requires_review      the amount depends on facts the data does not record
#                         (which money was spent first): zakat_due nil;
#                         lower_bound..upper_bound.
#   :missing_information  something blocking is unknown: zakat_due nil.
# +blockers+ lists every reason that applies, not only the one that decided
# the status. When the requested date is after a completed anniversary, the
# assessment is made on that anniversary (+assessed_on+), with the balances,
# prices and rates of that day; +requested_on+ keeps the date asked for.
class Zakat::Calculator
  POOLS = %i[gold silver money].freeze
  STATUSES = %i[due below_nisab hawl_not_completed insufficient_history requires_review missing_information].freeze
  # Missing figures that can only lower wealth (a debt's due amount): when
  # the assets alone are below Nisab, they cannot change the outcome.
  DEBT_ONLY_MISSING = %i[currently_due due_within_year].freeze

  Result = Data.define(
    :currency, :date, :hawl_start, :methodology, :rules, :rulebook_version, :nisab_basis, :prices,
    :lines, :pools, :steps, :missing, :total_assets, :total_deductions, :net_wealth, :nisab, :rate,
    :zakat_due, :above_nisab, :status, :projected_zakat_due, :continuity,
    :requested_on, :assessed_on, :estimated_zakat_due, :lower_bound, :upper_bound, :blockers, :anniversaries
  ) do
    def hawl_not_completed? = status == :hawl_not_completed
    def definitive? = status.in?(%i[due below_nisab])
    def bounded? = !lower_bound.nil?
    def asset_lines = lines.select(&:asset?)
    def liability_lines = lines.select(&:liability?)
    def blocking_missing? = missing.any?(&:blocking)
    def complete? = !blocking_missing? && !zakat_due.nil?
    def zakat_due_money = zakat_due && Money.new(zakat_due, currency)
    def nisab_money = nisab && Money.new(nisab, currency)
    def total_assets_money = Money.new(total_assets, currency)
    def total_deductions_money = Money.new(total_deductions, currency)
    def net_wealth_money = Money.new(net_wealth, currency)
  end

  Pool = Data.define(:key, :total, :deductions, :net, :nisab, :nisab_basis, :above_nisab, :zakat_due)

  attr_reader :profile, :date, :hawl_start

  def initialize(profile, date: Date.current, hawl_start: nil, collector: nil, overrides: {})
    @profile = profile
    @date = date
    @hawl_start = hawl_start
    @overrides = overrides.to_h.symbolize_keys
    @collector = collector || Zakat::AssetCollector.new(profile, date: date, hawl_start: hawl_start)
  end

  def result
    @result ||= build_result
  end

  def rules
    @rules ||= (@overrides[:rules] || profile.resolved_rules).to_h.stringify_keys
  end

  def nisab_basis
    (@overrides[:nisab_basis] || profile.nisab_basis).to_s
  end

  def prices
    @prices ||= profile.metal_prices(date: date, overrides: @overrides[:prices] || {})
  end

  private
    attr_reader :collector

    def rulebook
      profile.rulebook
    end

    def currency
      profile.currency
    end

    def scholar_choice(key)
      value = @overrides.dig(:scholar_choices, key.to_s) || profile.scholar_choices.to_h[key.to_s]
      Zakat::SCHOLAR_CHOICES.fetch(key.to_s).include?(value) ? value : nil
    end

    def items
      @items ||= begin
        values = (@overrides[:item_values] || {}).transform_keys(&:to_s)
        collected = collector.items.map do |item|
          values.key?(item.key) ? item.dup.tap { |copy| copy.value = BigDecimal(values[item.key].to_s) } : item
        end
        collected + Array(@overrides[:extra_items])
      end
    end

    def build_result
      redated = assessment_on_anniversary
      return redated if redated

      asset_lines = items.select(&:asset?).map { |item| asset_line(item) }
      deduction = Zakat::DebtDeduction.new(items: items, rule: rules.fetch("debt_deduction"))
      liability_lines = deduction.lines

      total_assets = asset_lines.select(&:included).sum(BigDecimal(0), &:zakatable)
      total_deductions = deduction.total
      net = [ total_assets - total_deductions, BigDecimal(0) ].max
      rate = rulebook.rate

      pools = build_pools(asset_lines, total_assets, total_deductions, :zakatable)
      bounded = asset_lines.any? { |line| line.included && line.bounded? }
      lower_pools = bounded ? build_pools(asset_lines, total_assets, total_deductions, :zakatable_lower) : pools
      due = pool_due(pools)
      lower_due = pool_due(lower_pools)
      nisab = combine? ? pools.first.nisab : nisab_for(nisab_basis)
      above = combine? ? pools.first.above_nisab : pools.any?(&:above_nisab)
      missing = missing(asset_lines, deduction)
      continuity = hawl_continuity
      below_definite = below_nisab_whatever_debts?(asset_lines, missing, nisab)
      status = status_for(missing, due, above, continuity, bounded && lower_due != due, below_definite)
      projected = status == :hawl_not_completed ? projection_from(running_start(continuity)) : nil

      amount = case status
      when :due then due
      when :below_nisab then BigDecimal(0)
      end

      Result.new(
        currency: currency, date: date, hawl_start: hawl_start,
        methodology: @overrides[:methodology] || profile.methodology,
        rules: rules, rulebook_version: rulebook.version, nisab_basis: nisab_basis, prices: prices,
        lines: asset_lines + liability_lines, pools: pools,
        steps: steps(total_assets, total_deductions, net, pools, rate, amount),
        missing: missing,
        total_assets: total_assets, total_deductions: total_deductions, net_wealth: net,
        nisab: nisab, rate: rate, zakat_due: amount&.round(2), above_nisab: above,
        status: status, projected_zakat_due: projected, continuity: continuity,
        requested_on: @overrides[:requested_on] || date, assessed_on: date,
        estimated_zakat_due: status == :insufficient_history ? due&.round(2) : nil,
        lower_bound: status == :requires_review ? lower_due&.round(2) : nil,
        upper_bound: status == :requires_review ? due&.round(2) : nil,
        blockers: blockers_for(status, missing, continuity, bounded && lower_due != due),
        anniversaries: anniversaries.map { |start, ends, _| { start_on: start, ends_on: ends } }
      )
    end

    def build_pools(asset_lines, total_assets, deductions, amount)
      if combine?
        combined_pool(asset_lines, total_assets, deductions, amount)
      else
        separate_pools(asset_lines, deductions, amount)
      end
    end

    def pool_due(pools)
      return nil if pools.any? { |pool| pool.zakat_due.nil? && pool.total.positive? }

      pools.sum(BigDecimal(0)) { |pool| pool.zakat_due || 0 }
    end

    # ALG-STATUS-01. Missing information first (unless the assets alone are
    # already below Nisab and only debt figures are missing), then the Hawl:
    # Zakat is owed only on a completed anniversary, never before it, then
    # Nisab on that day, then whether the amount is determined.
    def status_for(missing, due, above, continuity, undetermined, below_definite)
      return :below_nisab if below_definite
      return :missing_information if missing.any?(&:blocking) || due.nil?

      unless @overrides[:projection] || hawl_start.nil?
        entry = anniversaries.find { |_start, ends, _censored| ends == date }
        if entry.nil?
          return :below_nisab if continuity && !continuity.running? && !above

          return :hawl_not_completed
        end
        return :insufficient_history if entry[2] || @overrides[:censored]
      end
      return :below_nisab unless above
      return :requires_review if undetermined

      :due
    end

    def blockers_for(status, missing, continuity, undetermined)
      found = missing.select(&:blocking).map(&:key)
      found << :hawl_not_completed if status == :hawl_not_completed
      found << :history_before_start_unknown if status == :insufficient_history
      found << :spending_order_unknown if undetermined
      found << :price_or_rate_gaps if continuity&.approximation
      found << :hawl_start_unknown if hawl_start.nil? && !@overrides[:projection]
      found.uniq
    end

    # The assets alone (everything that counts toward Nisab) are below Nisab,
    # and the only blocking gaps are debt figures, which can only lower wealth.
    def below_nisab_whatever_debts?(asset_lines, missing, nisab)
      blocking = missing.select(&:blocking)
      return false if nisab.nil? || blocking.empty? || !blocking.all? { |info| info.key.in?(DEBT_ONLY_MISSING) }

      asset_lines.sum(BigDecimal(0)) { |line| line.nisab_amount || 0 } < nisab
    end

    # Completed Hawls up to the date: [[start, anniversary, censored], ...].
    # From the day-by-day scan when there is one; otherwise the Hijri
    # anniversaries of the Hawl start (nothing to check them against).
    def anniversaries
      @anniversaries ||= begin
        continuity = hawl_continuity
        if hawl_start.nil? || @overrides[:projection]
          []
        elsif continuity && continuity.known_days.positive? &&
              !(continuity.completed.empty? && continuity.unknown_days.positive? && !continuity.broken?)
          continuity.completed
        else
          # The Hawl could not be checked day by day (no counted account, or
          # days without a balance or a price and no break seen): the calendar
          # anniversaries, each unverified when a scan was attempted.
          list = []
          start = hawl_start
          while (ends = Zakat::HijriDate.from_date(start).next_year.to_date) <= date
            list << [ start, ends, !continuity.nil? ]
            start = ends
          end
          list
        end
      end
    end

    # When the date asked for is after the latest completed anniversary, the
    # assessment is that anniversary's: re-run on that day.
    def assessment_on_anniversary
      return nil if @overrides[:assessed_on_anniversary] || @overrides[:projection]

      start, ends, censored = anniversaries.last
      return nil if ends.nil? || ends >= date

      Zakat::Calculator.new(
        profile, date: ends, hawl_start: start,
        overrides: @overrides.except(:continuity).merge(assessed_on_anniversary: true, requested_on: date, censored: censored)
      ).result
    end

    def running_start(continuity)
      return continuity.effective_start_on if continuity&.running?

      anniversaries.last&.dig(1) || hawl_start
    end

    # What would be due on the same day if the Hawl that started on +start+
    # were complete: the same calculation from that start, Hawl not checked.
    def projection_from(start)
      return nil if start.nil?

      projected = Zakat::Calculator.new(profile, date: date, hawl_start: start, overrides: @overrides.merge(continuity: nil, projection: true)).result
      (projected.zakat_due || projected.upper_bound)&.round(2)
    end

    def hawl_continuity
      return @overrides[:continuity] if @overrides.key?(:continuity)
      return nil if hawl_start.nil?

      @hawl_continuity ||= Zakat::HawlTracker.new(profile, today: date).continuity(rule: rules["nisab_continuity"], start_on: hawl_start, basis: nisab_basis)
    end

    def combine?
      rules.fetch("combine_for_nisab") == "true"
    end

    # --- Nisab ---------------------------------------------------------------

    # Exact: the per-gram price is used as observed (no rounding before the
    # comparison; amounts are rounded once, at the end).
    def nisab_for(basis)
      price = prices[basis]
      price.missing? ? nil : price.per_gram * rulebook.nisab_grams(basis)
    end

    # The Nisab test uses everything that counts toward Nisab (nisab_amount);
    # the amount uses what is counted (+amount+: :zakatable, or
    # :zakatable_lower for the lower bound).
    def combined_pool(asset_lines, total, deductions, amount)
      nisab = nisab_for(nisab_basis)
      toward_nisab = asset_lines.sum(BigDecimal(0)) { |line| line.nisab_amount || 0 }
      counted = asset_lines.select(&:included).sum(BigDecimal(0)) { |line| line.public_send(amount) }
      net = [ counted - deductions, BigDecimal(0) ].max
      above = nisab && (toward_nisab - deductions).positive? && toward_nisab - deductions >= nisab
      due = nisab.nil? ? nil : (above ? net * rulebook.rate : BigDecimal(0))
      [ Pool.new(key: :combined, total: total, deductions: deductions, net: net, nisab: nisab, nisab_basis: nisab_basis, above_nisab: above, zakat_due: due) ]
    end

    # Gold and silver are each tested against their own Nisab; money and
    # trade goods against the member's choice for them, else their Nisab
    # basis. Debts come off money first, then gold, then silver.
    def separate_pools(asset_lines, deductions, amount)
      remaining = deductions
      %i[money gold silver].map { |key|
        in_pool = asset_lines.select { |line| line.pool == key }
        total = in_pool.select(&:included).sum(BigDecimal(0), &:zakatable)
        counted = in_pool.select(&:included).sum(BigDecimal(0)) { |line| line.public_send(amount) }
        toward_nisab = in_pool.sum(BigDecimal(0)) { |line| line.nisab_amount || 0 }
        taken = [ remaining, toward_nisab ].min
        remaining -= taken
        net = [ counted - taken, BigDecimal(0) ].max
        basis = case key
        when :gold then "gold"
        when :silver then "silver"
        else scholar_choice(:trade_goods_valuation) || nisab_basis
        end
        nisab = nisab_for(basis)
        above = nisab && (toward_nisab - taken).positive? && toward_nisab - taken >= nisab
        due = if toward_nisab.zero? then BigDecimal(0)
        elsif nisab.nil? then nil
        else above ? net * rulebook.rate : BigDecimal(0)
        end
        Pool.new(key: key, total: total, deductions: taken, net: net, nisab: nisab, nisab_basis: basis, above_nisab: above, zakat_due: due)
      }.sort_by { |pool| POOLS.index(pool.key) }
    end

    def steps(total_assets, deductions, net, pools, rate, due)
      [
        { key: "total_assets", amount: total_assets },
        { key: "deductions", amount: deductions, rule: "debt_deduction", value: rules["debt_deduction"] },
        { key: "net", amount: net },
        *pools.map { |pool|
          price = prices[pool.nisab_basis]
          { key: "nisab", pool: pool.key.to_s, basis: pool.nisab_basis, grams: rulebook.nisab_grams(pool.nisab_basis),
            price_per_gram: price.per_gram, price_source: price.source.to_s, nisab: pool.nisab, net: pool.net, above: pool.above_nisab }
        },
        { key: "rate", rate: rate },
        { key: "due", amount: due }
      ].map { |step| step.transform_values { |value| value.is_a?(BigDecimal) ? value.round(4) : value } }
    end

    # --- Missing information -------------------------------------------------

    def missing(asset_lines, deduction)
      found = collector.missing(rules: rules) + deduction.missing
      found += Array(@overrides[:extra_items]).filter_map { |item| collector.missing_for(item, rules: rules) }
      found += price_missing(asset_lines)
      found.uniq { |info| [ info.key, info.item_key ] }
    end

    def price_missing(asset_lines)
      metals = []
      metals << nisab_basis if prices[nisab_basis].missing?
      unless combine?
        metals << "gold" if prices.gold.missing? && asset_lines.any? { |line| line.pool == :gold }
        metals << "silver" if prices.silver.missing? && asset_lines.any? { |line| line.pool == :silver }
      end
      metals |= items.select { |item| item.asset? && item.by_weight? && prices[metal_of(item)].missing? }.map { |item| metal_of(item) }
      metals.uniq.map do |metal|
        key = prices[metal].stale? ? :price_stale : :price
        Zakat::AssetCollector::MissingInfo.new(key: key, item_key: "price:#{metal}", name: I18n.t("zakat.metals.#{metal}"), blocking: true)
      end
    end

    # --- Asset lines ---------------------------------------------------------

    def metal_of(item)
      item.category == :silver ? "silver" : "gold"
    end

    def value_of(item)
      return item.value unless item.by_weight?

      price = prices[metal_of(item)]
      return nil if price.missing?

      item.weight_grams * (item.purity || 1) * price.per_gram
    end

    def pool_of(item)
      case item.category
      when :gold, :gold_investment then :gold
      when :silver then :silver
      else :money
      end
    end

    def asset_line(item)
      value = value_of(item)
      line = ->(included, rule, reason, amount: value, params: {}, approximation: false, deferred: nil, deferred_kind: nil,
                toward_nisab: nil, lower: nil) {
        counted = included ? BigDecimal(amount.to_s) : BigDecimal(0)
        Zakat::BreakdownLine.new(
          item_key: item.key, source: item.source, name: item.name, category: item.category, side: :asset,
          value: value, zakatable: counted, included: included,
          rule: rule, reason: reason, reason_params: params, pool: pool_of(item), approximation: approximation,
          deferred: deferred, deferred_kind: deferred && deferred_kind,
          nisab_amount: toward_nisab, zakatable_lower: included && lower ? BigDecimal(lower.to_s) : nil
        )
      }

      return line.call(false, :user_choice, :not_your_share) if item.share.to_d.zero?
      return line.call(false, :app_default, (item.by_weight? ? :no_price : :no_rate)) if value.nil?
      return line.call(false, :user_choice, :excluded_by_you) if item.treatment == "exclude"
      return line.call(true, :user_choice, :included_by_you) if item.treatment == "include"

      if acquired_this_hawl?(item) && rules["acquired_during_hawl"] == "separate_hawl"
        # Its own Hawl has not run, so it is not counted in the amount, but it
        # counts toward Nisab (rulebook acquired_during_hawl note).
        return line.call(false, "acquired_during_hawl", :acquired_separate_hawl, params: { date: I18n.l(item.acquired_on) },
                         toward_nisab: value)
      end

      rule_line(item, value, line)
    end

    def acquired_this_hawl?(item)
      hawl_start.present? && item.acquired_on.present? && item.acquired_on > hawl_start
    end

    def rule_line(item, value, line)
      case item.category
      when :cash then cash_line(item, value, line)
      when :gold, :silver then metal_line(item, line)
      when :gold_investment then line.call(true, "gold_nisab_grams", :gold_investment)
      when :stocks, :crypto, :investment then market_line(item, line)
      when :business_inventory then trade_line(item.usage, line, reason: :trade_goods)
      when :commercial_real_estate, :other_asset then manual_usage_line(item, line)
      when :receivable then receivable_line(item, line)
      when :retirement, :restricted then restricted_line(line)
      when :minor_account then minor_line(line)
      when :personal_property, :vehicle then personal_line(item, line)
      when :business_property, :property, :other_account_asset then intent_line(item, line)
      else line.call(false, :app_default, :not_classified)
      end
    end

    # Under a separate Hawl only the lowest balance since the Hawl began is
    # counted (an approximation from daily balances); the rest is younger
    # than one year and is shown beside it: "not yet due" for the Maliki
    # school, "may be paid early (advance payment)" for the others. Under
    # join_hawl the whole balance counts; for the Palestinian methodology the
    # younger part is labelled as advance payment, permitted when needed.
    def cash_line(item, value, line)
      return line.call(true, "hawl", :cash) if hawl_start.nil?

      younger = item.hawl_floor && (value - [ item.hawl_floor, value ].min)
      younger = nil unless younger&.positive?

      if rules["acquired_during_hawl"] == "join_hawl"
        return line.call(true, "acquired_during_hawl", :cash_join_hawl_palestine, deferred: younger, deferred_kind: :advance_included) if younger && school == "palestine"

        return line.call(true, "acquired_during_hawl", :cash_join_hawl)
      end
      return line.call(true, "acquired_during_hawl", :cash_no_history, approximation: true) if item.hawl_floor.nil?

      # The lowest balance is the most that can be a year old (if withdrawals
      # spent the newest money first); the opening balance less every fall is
      # the least (oldest money spent first). The whole balance counts toward Nisab.
      floor = [ item.hawl_floor, value ].min
      lower = [ item.hawl_floor_lower || floor, floor ].min
      line.call(true, "acquired_during_hawl", :cash_separate_hawl, amount: floor, approximation: true,
                params: { date: I18n.l(hawl_start) }, deferred: younger,
                deferred_kind: school == "maliki" ? :not_yet_due : :advance_payment,
                toward_nisab: value, lower: lower)
    end

    # The school whose labels apply: the methodology, or a custom one's base.
    def school
      methodology = (@overrides[:methodology] || profile.methodology).to_s
      methodology == "custom" ? profile.custom_base_methodology.to_s : methodology
    end

    def metal_line(item, line)
      constant = item.category == :silver ? "silver_nisab_grams" : "gold_nisab_grams"

      case item.usage
      when "personal_jewelry"
        exempt = rules["jewelry_personal_use"] == "exempt"
        line.call(!exempt, "jewelry_personal_use", exempt ? :jewelry_exempt : :jewelry_zakatable)
      when "trade", "trade_waiting"
        trade_line(item.usage, line, reason: :trade_goods)
      else
        line.call(true, constant, item.by_weight? ? :metal_by_weight : :metal)
      end
    end

    def market_line(item, line)
      return trade_line(item.intent, line, reason: :trade_goods) if item.intent.in?(%w[trade trade_waiting])

      line.call(true, :app_default, :market_value)
    end

    def trade_line(usage, line, reason:)
      if usage == "trade_waiting"
        on_sale = rules["trade_goods_waiting"] == "on_sale"
        line.call(!on_sale, "trade_goods_waiting", on_sale ? :trade_waiting_on_sale : :trade_waiting_annual)
      else
        line.call(true, "trade_goods_waiting", reason)
      end
    end

    def manual_usage_line(item, line)
      case item.usage
      when "trade", "trade_waiting" then trade_line(item.usage, line, reason: :trade_goods)
      when nil then line.call(false, :app_default, :not_classified)
      else line.call(false, :app_default, :held_investment_not_covered)
      end
    end

    # Retirement funds, pensions and withheld entitlements (restricted_funds).
    # With no position for the methodology and no choice by the member, the
    # line waits for their Include or Exclude, as before.
    def restricted_line(line)
      case rules["restricted_funds"]
      when "on_receipt" then line.call(false, "restricted_funds", :restricted_on_receipt)
      when "annual_accessible_value" then line.call(true, "restricted_funds", :restricted_accessible_value)
      else line.call(false, :user_choice, :needs_confirmation)
      end
    end

    # Money owed to the member (receivables). A debt they expect to be repaid
    # follows the rule; a doubtful one is excluded under every preset (past
    # years are not covered by the rulebook); a dead debt carries no Zakat.
    def receivable_line(item, line)
      return line.call(false, :app_default, :not_classified) if item.collectability.nil?
      return line.call(false, "receivables", :receivable_dead) if item.collectability == "dead"
      return line.call(false, "receivables", :receivable_doubtful) if item.collectability == "doubtful"

      case rules["receivables"]
      when "zakatable_annually" then line.call(true, "receivables", :receivable_annual)
      when "on_receipt" then line.call(false, "receivables", :receivable_on_receipt)
      else
        choice = scholar_choice(:"receivables_#{item.collectability}")
        return line.call(false, :scholar_choice, :awaiting_your_choice) if choice.nil?

        line.call(choice == "include", :scholar_choice, choice == "include" ? :receivable_included : :receivable_excluded)
      end
    end

    def minor_line(line)
      choice = scholar_choice(:minor_accounts)
      return line.call(false, :scholar_choice, :awaiting_your_choice) if choice.nil?

      line.call(choice == "include", :scholar_choice, choice == "include" ? :minor_included : :minor_excluded)
    end

    def personal_line(item, line)
      return trade_line(item.intent, line, reason: :trade_goods) if item.intent.in?(%w[trade trade_waiting])
      return line.call(false, :user_choice, :rental_investment_choice) if item.intent.in?(%w[rental investment])

      line.call(false, :app_default, :personal_use)
    end

    def intent_line(item, line)
      case item.intent
      when nil then line.call(false, :app_default, :not_classified)
      when "personal_use" then line.call(false, :app_default, :personal_use)
      when "trade", "trade_waiting" then trade_line(item.intent, line, reason: :trade_goods)
      else line.call(false, :user_choice, :rental_investment_choice)
      end
    end
end
