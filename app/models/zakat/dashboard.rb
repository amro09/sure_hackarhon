# Everything the Zakat dashboard shows for one member, read once per request.
class Zakat::Dashboard
  attr_reader :profile, :date

  def initialize(profile, date: Date.current)
    @profile = profile
    @date = date
  end

  def rulebook
    profile.rulebook
  end

  def rules
    @rules ||= profile.resolved_rules
  end

  def prices
    result.prices
  end

  def nisab_price
    prices[profile.nisab_basis]
  end

  def nisab_grams
    rulebook.nisab_grams(profile.nisab_basis)
  end

  # nil when the basis metal has no price: the Nisab is then unknown, never zero.
  def nisab_money
    return nil if nisab_price.missing?

    Money.new(nisab_price.per_gram * nisab_grams, profile.currency)
  end

  def hawl
    @hawl ||= profile.hawl_tracker(today: date)
  end

  def collector
    @collector ||= Zakat::AssetCollector.new(profile, date: date, hawl_start: hawl.start_on)
  end

  def result
    @result ||= Zakat::Calculator.new(profile, date: date, hawl_start: hawl.start_on, collector: collector).result
  end

  def missing
    result.missing
  end

  def reminders
    @reminders ||= Zakat::Reminders.new(profile, today: date, dashboard: self)
  end

  def hijri_today
    Zakat::HijriDate.from_date(date)
  end
end
