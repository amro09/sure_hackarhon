# Daily: keeps the stored gold, silver and currency rates the Zakat Hawl scan
# reads up to date (the last +days+ days, so a missed run is caught up).
class ZakatRatesJob < ApplicationJob
  queue_as :scheduled

  def perform(days: 10)
    result = Zakat::RateBackfill.new(start_date: Date.current - days, end_date: Date.current).call
    Rails.logger.warn("Zakat rates not updated: #{result.blocked}") if result.blocked
    result
  end
end
