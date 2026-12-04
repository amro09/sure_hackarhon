# The tabular (arithmetic) Islamic calendar: civil epoch (16 July 622 Julian,
# JDN 1948440) with leap years 2, 5, 7, 10, 13, 16, 18, 21, 24, 26 and 29 of
# each 30-year cycle. It can differ by a day or two from moon sighting or the
# Umm al-Qura calendar; the UI says so wherever a Hijri date is shown.
class Zakat::HijriDate
  include Comparable

  EPOCH_JDN = 1_948_440
  MONTH_KEYS = %w[
    muharram safar rabi_al_awwal rabi_al_akhir jumada_al_ula jumada_al_akhirah
    rajab shaban ramadan shawwal dhu_al_qadah dhu_al_hijjah
  ].freeze

  attr_reader :year, :month, :day

  class << self
    def from_date(date)
      jdn = date.to_date.jd
      year = ((30 * (jdn - EPOCH_JDN)) + 10_646) / 10_631
      month = [ 12, (((jdn - (29 + jdn_for(year, 1, 1))) / 29.5).ceil + 1) ].min
      month = 1 if month < 1
      day = jdn - jdn_for(year, month, 1) + 1
      new(year, month, day)
    end

    def today
      from_date(Date.current)
    end

    def leap_year?(year)
      ((14 + (11 * year)) % 30) < 11
    end

    def days_in_month(year, month)
      return 30 if month.odd?
      return 30 if month == 12 && leap_year?(year)

      29
    end

    def jdn_for(year, month, day)
      day + (29.5 * (month - 1)).ceil + ((year - 1) * 354) + ((3 + (11 * year)) / 30) + EPOCH_JDN - 1
    end
  end

  def initialize(year, month, day)
    raise ArgumentError, "invalid Hijri month #{month}" unless (1..12).cover?(month)
    raise ArgumentError, "invalid Hijri day #{day}" unless (1..self.class.days_in_month(year, month)).cover?(day)

    @year = year
    @month = month
    @day = day
  end

  def to_date
    Date.jd(self.class.jdn_for(year, month, day))
  end

  # The same day and month one Hijri year later; day 30 becomes 29 when the
  # month has only 29 days that year.
  def next_year
    following = year + 1
    self.class.new(following, month, [ day, self.class.days_in_month(following, month) ].min)
  end

  def month_key
    MONTH_KEYS[month - 1]
  end

  def month_name
    I18n.t("zakat.hijri.months.#{month_key}")
  end

  def to_s
    I18n.t("zakat.hijri.format", day: day, month: month_name, year: year)
  end

  def <=>(other)
    [ year, month, day ] <=> [ other.year, other.month, other.day ]
  end

  def to_h
    { year: year, month: month, day: day, month_name: month_name, label: to_s }
  end
end
