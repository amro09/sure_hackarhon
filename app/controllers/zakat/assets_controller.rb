class Zakat::AssetsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def index
    @collector = Zakat::AssetCollector.new(zakat_profile, hawl_start: zakat_profile.hawl_start_on)
    @owned_items, @shared_items = @collector.owned_and_shared_items
    @manual_items = @collector.items.select(&:manual?)
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end
end
