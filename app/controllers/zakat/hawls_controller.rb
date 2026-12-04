class Zakat::HawlsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def show
    @hawl = zakat_profile.hawl_tracker
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end
end
