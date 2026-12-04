class Zakat::CalculatorsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def show
    @calculator = Zakat::Calculator.new(zakat_profile, hawl_start: zakat_profile.hawl_tracker.start_on)
    @result = @calculator.result
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end
end
