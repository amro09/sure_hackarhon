# The what-if simulator. A GET form: the inputs live in the query string and
# nothing is saved.
class Zakat::SimulationsController < ApplicationController
  include ZakatScoped

  before_action :require_zakat_profile!

  def show
    @simulation = Zakat::Simulation.new(zakat_profile, simulation_params)
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end

  private
    def simulation_params
      params.fetch(:simulation, {}).permit(:crypto_price_percent, item_values: {}, prices: %i[gold silver], extras: %i[name kind amount due_within_year]).to_h
    end
end
