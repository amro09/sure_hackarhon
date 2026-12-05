class Zakat::AssetsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def index
    hawl_start = zakat_profile.hawl_tracker.start_on
    @collector = Zakat::AssetCollector.new(zakat_profile, hawl_start: hawl_start)
    # Crypto accounts and holdings are listed once, in Digital assets.
    not_crypto = ->(item) { item.asset? && !item.crypto? }
    @owned_items, @shared_items = @collector.owned_and_shared_items.map { |items| items.select(&not_crypto) }
    @manual_items = @collector.items.select(&:manual?).select(&not_crypto)
    @debt_rule = zakat_profile.resolved_rules.fetch(Zakat::DebtDeduction::RULE)
    @deduction = Zakat::DebtDeduction.new(items: @collector.items, rule: @debt_rule)
    @missing = @collector.missing + @deduction.missing
    load_digital_assets(hawl_start)
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end

  private
    def load_digital_assets(hawl_start)
      @crypto_enabled = Zakat::CryptoPolicy.enabled?
      return unless @crypto_enabled

      @crypto_result = Zakat::Calculator.new(zakat_profile, hawl_start: hawl_start, collector: @collector).result if @collector.items.any?(&:crypto?)
      @crypto_lines = @crypto_result&.crypto_lines || []
    end
end
