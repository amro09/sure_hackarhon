class Zakat::AssetsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def index
    @collector = Zakat::AssetCollector.new(zakat_profile, hawl_start: zakat_profile.hawl_tracker.start_on)
    @owned_items, @shared_items = @collector.owned_and_shared_items.map { |items| items.select(&:asset?) }
    @manual_items = @collector.items.select(&:manual?).select(&:asset?)
    @debt_rule = zakat_profile.resolved_rules.fetch(Zakat::DebtDeduction::RULE)
    @deduction = Zakat::DebtDeduction.new(items: @collector.items, rule: @debt_rule)
    @missing = @collector.missing + @deduction.missing
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end
end
