# Applies the member's resolved rules to their Zakat items, line by line, and
# returns the result: every line's inclusion, counted amount, the rule that
# decided it and a reason; the steps from total assets to the amount due; and
# what is still missing. It never assumes an asset is Zakatable, and it never
# writes anything (the exchange-rate lookups it triggers keep their own cache).
#
# Overrides, for the simulator: rules: (a full rule set), nisab_basis:,
# prices: { gold:, silver: } per gram, item_values: { item key => value },
# extra_items: [Zakat::AssetCollector::Item], scholar_choices:.
class Zakat::Calculator
  POOLS = %i[gold silver money].freeze

  Result = Data.define(
    :currency, :date, :hawl_start, :methodology, :rules, :rulebook_version, :nisab_basis, :prices,
    :lines, :pools, :steps, :missing, :total_assets, :total_deductions, :net_wealth, :nisab, :rate,
    :zakat_due, :above_nisab, :status, :projected_zakat_due, :continuity,
    :known_subtotal, :conditional_estimate, :crypto_mode
  ) do
    # +known_subtotal+ / +conditional_estimate+: set only when a crypto
    # holding is unresolved (NEEDS_DATA or REQUIRES_REVIEW). zakat_due is then
    # nil, never zero: the net wealth of what is known, and the Zakat on it
    # when that alone reaches Nisab. +crypto_mode+: :production or :demo.
    def crypto_lines = lines.select(&:crypto)
    def hawl_not_completed? = status == :hawl_not_completed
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
      asset_lines = items.select(&:asset?).map { |item| asset_line(item) }
      deduction = Zakat::DebtDeduction.new(items: items, rule: rules.fetch("debt_deduction"))
      liability_lines = deduction.lines

      total_assets = asset_lines.select(&:included).sum(BigDecimal(0), &:zakatable)
      total_deductions = deduction.total
      net = [ total_assets - total_deductions, BigDecimal(0) ].max
      rate = rulebook.rate

      pools = combine? ? combined_pool(net, total_assets, total_deductions) : separate_pools(asset_lines, total_deductions)
      due = pools.any? { |pool| pool.zakat_due.nil? && pool.total.positive? } ? nil : pools.sum(BigDecimal(0)) { |pool| pool.zakat_due || 0 }
      nisab = combine? ? pools.first.nisab : nisab_for(nisab_basis)
      above = combine? ? pools.first.above_nisab : pools.any?(&:above_nisab)
      missing = missing(asset_lines, deduction)
      continuity = hawl_continuity
      status = status_for(missing, due, above, continuity)
      projected = status == :hawl_not_completed ? projection_from(continuity.effective_start_on) : nil
      due = BigDecimal(0) if status == :hawl_not_completed
      status, due, known_subtotal, conditional = crypto_outcome(asset_lines, status, due, net)

      Result.new(
        currency: currency, date: date, hawl_start: hawl_start,
        methodology: @overrides[:methodology] || profile.methodology,
        rules: rules, rulebook_version: rulebook.version, nisab_basis: nisab_basis, prices: prices,
        lines: asset_lines + liability_lines, pools: pools,
        steps: steps(total_assets, total_deductions, net, pools, rate, due),
        missing: missing,
        total_assets: total_assets, total_deductions: total_deductions, net_wealth: net,
        nisab: nisab, rate: rate, zakat_due: due&.round(2), above_nisab: above,
        status: status, projected_zakat_due: projected, continuity: continuity,
        known_subtotal: known_subtotal, conditional_estimate: conditional&.round(2),
        crypto_mode: Zakat::CryptoPolicy.enabled? ? crypto_mode : nil
      )
    end

    # Spec v1.1 §6: with any crypto holding unresolved (NEEDS_DATA,
    # REQUIRES_REVIEW) there is no final amount. The known subtotal (net
    # wealth of everything counted) is kept, and the Zakat on it when it alone
    # reaches Nisab, as a conditional estimate. The status is PARTIAL_ESTIMATE
    # when some crypto was counted (demo mode), else REQUIRES_REVIEW, else
    # NEEDS_DATA (missing_information). Without crypto nothing changes.
    def crypto_outcome(asset_lines, status, due, net)
      unresolved = asset_lines.select { |line| line.crypto_state.in?(Zakat::CryptoPolicy::UNRESOLVED_STATES) }
      return [ status, due, nil, nil ] if unresolved.empty? || !status.in?(%i[due below_nisab])

      conditional = status == :due ? due : nil
      status = if asset_lines.any? { |line| line.crypto && line.included } then :partial_estimate
      elsif unresolved.any? { |line| line.crypto_state == :requires_review } then :requires_review
      else :missing_information
      end
      [ status, nil, net, conditional ]
    end

    def crypto_mode
      demo = @overrides.key?(:crypto_demo_mode) ? @overrides[:crypto_demo_mode] : profile.crypto_demo_mode
      demo ? :demo : :production
    end

    # A crypto holding under the draft policy crypto_nzf_draft_v1. Only an
    # ELIGIBLE holding (CZ01/CZ02) in demo mode is counted, through the same
    # rules as money (pool, Nisab basis, acquired_during_hawl, debts). In
    # production mode it is REQUIRES_REVIEW: the policy is not approved.
    def crypto_line(item, value, line)
      classification = item.crypto
      state = classification.state
      reason = classification.reason_key
      if state == :eligible && value.nil?
        state, reason = :needs_data, :no_rate
      elsif state == :eligible && crypto_mode == :production && !Zakat::CryptoPolicy.policy_approved?
        state, reason = :requires_review, :policy_not_approved
      end

      built = if state != :eligible
        line.call(false, :crypto_policy, :"crypto_#{state}")
      elsif acquired_this_hawl?(item) && rules["acquired_during_hawl"] == "separate_hawl"
        line.call(false, "acquired_during_hawl", :acquired_separate_hawl, params: { date: I18n.l(item.acquired_on) })
      else
        line.call(true, :crypto_policy, :crypto_conditional_estimate)
      end

      built.with(crypto: {
        cz_code: classification.cz_code, state: state, reason_key: reason, source_ids: classification.source_ids,
        policy_id: Zakat::CryptoPolicy.policy_id, mode: crypto_mode, **(item.crypto_price || {})
      })
    end

    # ALG-STATUS-01: missing information first, then Nisab, then the Hawl. A
    # Hawl the nisab_continuity rule broke, and that has not run a full year
    # since, owes nothing yet; the amount it would owe is kept as a projection.
    #
    # After a break the wealth is tested on the scan: still below Nisab means
    # below_nisab; back at or above it means a new Hawl that has not run a
    # year (its lowest-balance figures belong to the new start, not the old).
    def status_for(missing, due, above, continuity)
      return :missing_information if missing.any?(&:blocking) || due.nil?
      if continuity&.broken?
        return :below_nisab unless continuity.running?
        return :hawl_not_completed if continuity.completes_on > date
      end
      return :below_nisab unless above

      :due
    end

    # What would be due on the same day if the Hawl that restarted on
    # +start+ were complete: the same calculation from the new start.
    def projection_from(start)
      Zakat::Calculator.new(profile, date: date, hawl_start: start, overrides: @overrides.merge(continuity: nil)).result.zakat_due&.round(2)
    end

    def hawl_continuity
      return @overrides[:continuity] if @overrides.key?(:continuity)
      return nil if hawl_start.nil?

      Zakat::HawlTracker.new(profile, today: date).continuity(rule: rules["nisab_continuity"], start_on: hawl_start, basis: nisab_basis)
    end

    def combine?
      rules.fetch("combine_for_nisab") == "true"
    end

    # --- Nisab ---------------------------------------------------------------

    def nisab_for(basis)
      price = prices[basis]
      price.missing? ? nil : (price.per_gram * rulebook.nisab_grams(basis)).round(4)
    end

    def combined_pool(net, total, deductions)
      nisab = nisab_for(nisab_basis)
      above = nisab && net.positive? && net >= nisab
      due = nisab.nil? ? nil : (above ? net * rulebook.rate : BigDecimal(0))
      [ Pool.new(key: :combined, total: total, deductions: deductions, net: net, nisab: nisab, nisab_basis: nisab_basis, above_nisab: above, zakat_due: due) ]
    end

    # Gold and silver are each tested against their own Nisab; money and
    # trade goods against the member's choice for them, else their Nisab
    # basis. Debts come off money first, then gold, then silver.
    def separate_pools(asset_lines, deductions)
      remaining = deductions
      %i[money gold silver].map { |key|
        total = asset_lines.select { |line| line.included && line.pool == key }.sum(BigDecimal(0), &:zakatable)
        taken = [ remaining, total ].min
        remaining -= taken
        net = total - taken
        basis = case key
        when :gold then "gold"
        when :silver then "silver"
        else scholar_choice(:trade_goods_valuation) || nisab_basis
        end
        nisab = nisab_for(basis)
        above = nisab && net.positive? && net >= nisab
        due = if total.zero? then BigDecimal(0)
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
        Zakat::AssetCollector::MissingInfo.new(key: :price, item_key: "price:#{metal}", name: I18n.t("zakat.metals.#{metal}"), blocking: true)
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

      (item.weight_grams * (item.purity || 1) * price.per_gram).round(4)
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
      line = ->(included, rule, reason, amount: value, params: {}, approximation: false, deferred: nil, deferred_kind: nil) {
        Zakat::BreakdownLine.new(
          item_key: item.key, source: item.source, name: item.name, category: item.category, side: :asset,
          value: value, zakatable: included ? BigDecimal(amount.to_s) : BigDecimal(0), included: included,
          rule: rule, reason: reason, reason_params: params, pool: pool_of(item), approximation: approximation,
          deferred: deferred, deferred_kind: deferred && deferred_kind
        )
      }

      return line.call(false, :user_choice, :not_your_share) if item.share.to_d.zero?
      return line.call(false, :user_choice, :excluded_by_you) if item.crypto? && item.treatment == "exclude"
      return crypto_line(item, value, line) if item.crypto?
      return line.call(false, :app_default, (item.by_weight? ? :no_price : :no_rate)) if value.nil?
      return line.call(false, :user_choice, :excluded_by_you) if item.treatment == "exclude"
      return line.call(true, :user_choice, :included_by_you) if item.treatment == "include"

      if acquired_this_hawl?(item) && rules["acquired_during_hawl"] == "separate_hawl"
        return line.call(false, "acquired_during_hawl", :acquired_separate_hawl, params: { date: I18n.l(item.acquired_on) })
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

      floor = [ item.hawl_floor, value ].min
      line.call(true, "acquired_during_hawl", :cash_separate_hawl, amount: floor, approximation: true,
                params: { date: I18n.l(hawl_start) }, deferred: younger,
                deferred_kind: school == "maliki" ? :not_yet_due : :advance_payment)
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
