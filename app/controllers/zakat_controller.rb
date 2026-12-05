class ZakatController < ApplicationController
  include ZakatScoped

  def show
    @breadcrumbs = zakat_breadcrumbs
    return unless zakat_profile

    @dashboard = Zakat::Dashboard.new(zakat_profile)
  end
end
