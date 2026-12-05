require "test_helper"

class Zakat::HijriDateTest < ActiveSupport::TestCase
  test "known dates on the tabular calendar" do
    ramadan = Zakat::HijriDate.from_date(Date.new(2026, 2, 18))
    assert_equal [ 1447, 9, 1 ], [ ramadan.year, ramadan.month, ramadan.day ]
    assert_equal "ramadan", ramadan.month_key

    today = Zakat::HijriDate.from_date(Date.new(2026, 12, 4))
    assert_equal [ 1448, 6, 23 ], [ today.year, today.month, today.day ]
    assert_equal "23 Jumada al-Akhirah 1448 AH", today.to_s

    assert_equal Date.new(2026, 2, 18), Zakat::HijriDate.new(1447, 9, 1).to_date
  end

  test "every Gregorian day from 1937 to 2077 round-trips" do
    (Date.new(1937, 1, 1)..Date.new(2077, 12, 31)).step(1).each do |date|
      assert_equal date, Zakat::HijriDate.from_date(date).to_date, "round trip failed for #{date}"
    end
  end

  test "every Hijri day of thirty-one years round-trips and follows the previous day" do
    previous = nil
    (1440..1470).each do |year|
      (1..12).each do |month|
        (1..Zakat::HijriDate.days_in_month(year, month)).each do |day|
          hijri = Zakat::HijriDate.new(year, month, day)
          gregorian = hijri.to_date
          assert_equal hijri, Zakat::HijriDate.from_date(gregorian)
          assert_equal previous + 1, gregorian if previous
          previous = gregorian
        end
      end
    end
  end

  test "a year has 354 or 355 days, 11 leap years in each 30-year cycle" do
    (1441..1470).each do |year|
      length = Zakat::HijriDate.new(year + 1, 1, 1).to_date - Zakat::HijriDate.new(year, 1, 1).to_date
      assert_equal(Zakat::HijriDate.leap_year?(year) ? 355 : 354, length)
    end
    assert_equal 11, (1441..1470).count { |year| Zakat::HijriDate.leap_year?(year) }
  end

  test "next_year keeps the day and month, clamping day 30 to 29" do
    start = Zakat::HijriDate.new(1447, 9, 1)
    assert_equal Zakat::HijriDate.new(1448, 9, 1), start.next_year

    leap = (1440..1470).find { |year| Zakat::HijriDate.leap_year?(year) && !Zakat::HijriDate.leap_year?(year + 1) }
    assert_equal Zakat::HijriDate.new(leap + 1, 12, 29), Zakat::HijriDate.new(leap, 12, 30).next_year
  end

  test "rejects impossible dates" do
    assert_raises(ArgumentError) { Zakat::HijriDate.new(1447, 13, 1) }
    assert_raises(ArgumentError) { Zakat::HijriDate.new(1447, 2, 30) }
  end
end
