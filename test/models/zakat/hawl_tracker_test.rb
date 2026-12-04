require "test_helper"

class Zakat::HawlTrackerTest < ActiveSupport::TestCase
  include BalanceTestHelper

  setup do
    @profile = zakat_profiles(:admin)
    @account = accounts(:depository)
    # Gold at 100 per gram: the Nisab (85 g) is 8,500 USD.
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: 100 * Zakat::TROY_OUNCE_GRAMS, date: Date.current))
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAG")).returns(OpenStruct.new(rate: Zakat::TROY_OUNCE_GRAMS, date: Date.current))
    Balance.where(account_id: @profile.family.accounts.select(:id)).delete_all
    # Dated daily observations for every day the tests look at.
    store_synthetic_metal_prices(start_on: Date.new(2026, 1, 1), end_on: Date.new(2027, 3, 31))
  end

  def tracker(today)
    Zakat::HawlTracker.new(@profile, today: today)
  end

  def save_record(start_on, end_on)
    @profile.calculations.create!(
      hawl_start_on: start_on, hawl_end_on: end_on, hijri_label: Zakat::HijriDate.from_date(end_on).to_s,
      methodology: "hanafi", rulebook_version: 1, nisab_basis: "gold", gold_price_per_gram: 100,
      silver_price_per_gram: 1, price_source: "live", prices_on: end_on, nisab_amount: 8500,
      total_assets: 10_000, total_deductions: 0, net_wealth: 10_000, rate: 0.025, zakat_due: 250, currency: "USD"
    )
  end

  test "the Hawl ends on the same Hijri day one Hijri year later" do
    hawl = tracker(Date.new(2026, 12, 4))

    assert_equal Date.new(2026, 2, 18), hawl.start_on
    assert_equal "1 Ramadan 1447 AH", hawl.start_hijri.to_s
    assert_equal Date.new(2027, 2, 8), hawl.end_on
    assert_equal "1 Ramadan 1448 AH", hawl.end_hijri.to_s
    assert_equal 355, hawl.days_total
  end

  test "status, days left and progress move with today" do
    in_progress = tracker(Date.new(2026, 12, 4))
    assert_equal :in_progress, in_progress.status
    assert_equal 66, in_progress.days_left
    assert_equal (289.0 / 355).round(4), in_progress.progress

    due = tracker(Date.new(2027, 2, 8))
    assert_equal :due, due.status
    assert_equal 0, due.days_left
    assert_equal 1.0, due.progress
  end

  test "without a start date the Hawl has not started" do
    @profile.update!(hawl_start_on: nil)
    hawl = tracker(Date.new(2026, 12, 4))

    assert_equal :not_started, hawl.status
    assert_nil hawl.end_on
    assert_nil hawl.days_left
    assert_equal [], hawl.series
  end

  test "after a yearly record, the next Hawl starts the day the record ended" do
    save_record(Date.new(2026, 2, 18), Date.new(2027, 2, 8))
    hawl = tracker(Date.new(2027, 3, 1))

    assert_equal Date.new(2027, 2, 8), hawl.start_on
    assert_equal :in_progress, hawl.status
    assert_equal Zakat::HijriDate.from_date(Date.new(2027, 2, 8)).next_year.to_date, hawl.end_on
  end

  test "the series samples balances weekly against each week's own Nisab" do
    @profile.update!(hawl_start_on: Date.new(2026, 11, 1))
    create_balance(account: @account, date: Date.new(2026, 10, 25), balance: 9000)
    create_balance(account: @account, date: Date.new(2026, 11, 10), balance: 7000)
    create_balance(account: @account, date: Date.new(2026, 11, 20), balance: 12_000)

    series = tracker(Date.new(2026, 12, 4)).series

    assert_equal [ Date.new(2026, 11, 1), Date.new(2026, 11, 8), Date.new(2026, 11, 15), Date.new(2026, 11, 22), Date.new(2026, 11, 29), Date.new(2026, 12, 4) ], series.map(&:date)
    assert_equal [ 9000, 9000, 7000, 12_000, 12_000, 12_000 ], series.map { |point| point.wealth.to_i }
    assert series.all? { |point| point.nisab == 8500 }
  end

  test "a dip below Nisab is flagged only when the member chose the whole Hawl" do
    @profile.update!(hawl_start_on: Date.new(2026, 11, 1))
    create_balance(account: @account, date: Date.new(2026, 10, 25), balance: 9000)
    create_balance(account: @account, date: Date.new(2026, 11, 10), balance: 7000)
    create_balance(account: @account, date: Date.new(2026, 11, 20), balance: 12_000)

    assert_nil tracker(Date.new(2026, 12, 4)).dipped_below_nisab_on

    @profile.update!(scholar_choices: { "nisab_during_hawl" => "whole_hawl" })
    assert_equal Date.new(2026, 11, 15), tracker(Date.new(2026, 12, 4)).dipped_below_nisab_on
  end

  test "an excluded account is left out of the series" do
    @profile.update!(hawl_start_on: Date.new(2026, 11, 1))
    create_balance(account: @account, date: Date.new(2026, 10, 25), balance: 9000)
    @profile.account_settings.create!(account: @account, treatment: "exclude")

    assert tracker(Date.new(2026, 12, 4)).series.all? { |point| point.wealth.zero? }
  end

  test "suggests the first day of the latest stretch at or above Nisab" do
    create_balance(account: @account, date: Date.new(2026, 6, 1), balance: 9000)
    create_balance(account: @account, date: Date.new(2026, 7, 1), balance: 3000)
    create_balance(account: @account, date: Date.new(2026, 8, 15), balance: 10_000)

    assert_equal Date.new(2026, 8, 15), tracker(Date.new(2026, 12, 4)).suggested_start_on
  end

  test "no suggestion while today's balances are below Nisab or there is no price" do
    create_balance(account: @account, date: Date.new(2026, 6, 1), balance: 3000)
    assert_nil tracker(Date.new(2026, 12, 4)).suggested_start_on

    create_balance(account: @account, date: Date.new(2026, 8, 1), balance: 10_000)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.where(from_currency: %w[XAU XAG]).delete_all
    assert_nil tracker(Date.new(2026, 12, 4)).suggested_start_on
  end

  test "H-04: the suggested start compares each past day with that day's Nisab, not today's" do
    store_daily_rates(from: "XAU", start_on: Date.new(2026, 10, 1), end_on: Date.new(2027, 3, 31), per_gram: 90)
    create_balance(account: @account, date: Date.new(2026, 6, 1), balance: 8000)

    # Today's Nisab is 85 x 90 = 7,650, which 8,000 meets; before 1 October it
    # was 8,500, which 8,000 did not. The Hawl can only have started on 1 October.
    assert_equal Date.new(2026, 10, 1), tracker(Date.new(2026, 12, 4)).suggested_start_on
  end

  test "the chart payload uses the profile currency and both series" do
    @profile.update!(hawl_start_on: Date.new(2026, 11, 1))
    create_balance(account: @account, date: Date.new(2026, 10, 25), balance: 9000)

    payload = tracker(Date.new(2026, 12, 4)).chart_payload

    assert_equal "USD", payload[:currency]
    assert_equal [ I18n.t("zakat.hawls.chart.wealth"), I18n.t("zakat.hawls.chart.nisab") ], payload[:series].map { |series| series[:name] }
    assert_equal 9000.0, payload[:series].first[:values].first[:value]
  end
end
