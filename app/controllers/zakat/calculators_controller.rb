class Zakat::CalculatorsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def show
    @dashboard = Zakat::Dashboard.new(zakat_profile)
    @result = @dashboard.result
    @record = Zakat::YearlyRecord.new(zakat_profile, dashboard: @dashboard)
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end
end
