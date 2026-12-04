require "test_helper"

class Zakat::RemindersTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  setup do
    # The member counts 0% of the accounts shared with them, so their wealth
    # is exactly what each test adds by hand.
    @user = users(:family_member)
    @user.update!(preferences: (@user.preferences || {}).merge("preview_features_enabled" => true))
    @profile = Zakat::Profile.create!(user: @user, family: @user.family, currency: "USD", methodology: "hanafi", nisab_basis: "gold", hawl_start_on: Date.new(2026, 2, 18))
    @due = Date.new(2027, 2, 8)
    stub_gold(100) # Nisab 8,500 USD
  end

  # Reminders are computed for dates up to and past the due date; a price
  # observed today is stale for those dates (H-02), so the same price is also
  # stored as a daily history for the whole period.
  def stub_gold(per_gram)
    if per_gram
      store_daily_rates(from: "XAU", start_on: Date.new(2026, 1, 1), end_on: Date.new(2027, 6, 30), per_gram: per_gram)
      store_daily_rates(from: "XAG", start_on: Date.new(2026, 1, 1), end_on: Date.new(2027, 6, 30), per_gram: 1)
    else
      ExchangeRate.where(from_currency: %w[XAU XAG]).delete_all
    end
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
    ExchangeRate.stubs(:find_or_fetch_rate).with(has_entries(from: "XAU")).returns(OpenStruct.new(rate: per_gram * Zakat::TROY_OUNCE_GRAMS, date: Date.current)) if per_gram
  end

  def reminders(today)
    Zakat::Reminders.new(@profile.reload, today: today)
  end

  def kinds(today)
    reminders(today).alerts.map(&:kind)
  end

  def add_cash(amount)
    @profile.manual_assets.create!(name: "Savings", kind: "cash", amount: amount, currency: "USD")
  end

  test "the due date reminder starts the chosen number of days ahead" do
    assert_not_includes kinds(@due - 8), :due_soon

    alert = reminders(@due - 7).alerts.find { |entry| entry.kind == :due_soon }
    assert_equal 7, alert.params[:count]
    assert_equal "1 Ramadan 1448 AH", alert.params[:hijri]

    @profile.update!(reminder_days_before: 0)
    assert_not_includes kinds(@due - 1), :due_soon
  end

  test "the Hawl is complete on its last day and until a yearly record is saved" do
    assert_includes kinds(@due), :hawl_complete
    assert_includes kinds(@due + 30), :hawl_complete
    assert_not_includes kinds(@due), :due_soon
  end

  test "each reminder is emailed once" do
    travel_to @due - 3 do
      assert_emails 1 do
        reminders(Date.current).deliver!
      end
      assert_no_emails do
        reminders(Date.current).deliver!
      end
    end

    assert @profile.reload.notification_log["sent"].key?("due_soon:2027-02-08")
  end

  test "reminders the member turned off are not emailed but still shown" do
    @profile.update!(notify_due: false)

    assert_includes kinds(@due - 3), :due_soon
    assert_empty reminders(@due - 3).pending
    assert_no_emails { reminders(@due - 3).deliver! }
  end

  test "wealth reaching Nisab and falling below it are each reported once" do
    today = Date.new(2026, 12, 4)
    assert_empty reminders(today).alerts, "below Nisab with nothing recorded is not a change"

    cash = add_cash(10_000)
    assert_equal [ :nisab_reached ], reminders(today).pending.map(&:kind)
    assert_emails(1) { reminders(today).deliver! }
    assert_equal true, @profile.reload.notification_log["nisab_above"]
    assert_no_emails { reminders(today + 1).deliver! }

    # The dashboard keeps showing the recorded change for a while.
    assert_includes kinds(today + 29), :nisab_reached
    assert_not_includes kinds(today + 30), :nisab_reached

    cash.update!(amount: 1_000)
    assert_equal [ :nisab_fell ], reminders(today + 40).pending.map(&:kind)
    assert_emails(1) { reminders(today + 40).deliver! }
    assert_equal false, @profile.reload.notification_log["nisab_above"]
  end

  test "no Nisab reminder while the metal price is missing" do
    add_cash(10_000)
    stub_gold(nil)

    assert_not_includes kinds(Date.new(2026, 12, 4)), :nisab_reached
  end

  test "missing information is emailed again only when what is missing changes" do
    today = Date.new(2026, 12, 4)
    @profile.manual_assets.create!(name: "Loan to a friend", kind: "receivable", amount: 500, currency: "USD")

    assert_emails(1) { reminders(today).deliver! }
    assert_no_emails { reminders(today + 1).deliver! }

    @profile.manual_assets.create!(name: "Loan to a cousin", kind: "receivable", amount: 300, currency: "USD")
    assert_emails(1) { reminders(today + 2).deliver! }
  end

  test "unpaid Zakat from a saved record is a reminder a week after the Hawl, until it is paid" do
    calculation = @profile.calculations.create!(
      hawl_start_on: Date.new(2026, 2, 18), hawl_end_on: @due, hijri_label: "1 Ramadan 1448 AH",
      methodology: "hanafi", rulebook_version: 1, nisab_basis: "gold", gold_price_per_gram: 100,
      silver_price_per_gram: 1, price_source: "live", prices_on: @due, nisab_amount: 8500,
      total_assets: 10_000, total_deductions: 0, net_wealth: 10_000, rate: 0.025, zakat_due: 250, currency: "USD"
    )

    assert_not_includes kinds(@due + 6), :unpaid
    assert_includes kinds(@due + 7), :unpaid
    assert_not_includes kinds(@due + 7), :hawl_complete, "the saved record starts the next Hawl"

    @profile.payments.create!(calculation: calculation, amount: 250, currency: "USD", paid_on: @due + 2)
    assert_not_includes kinds(@due + 7), :unpaid
  end

  test "the log drops sent keys older than two years" do
    @profile.update_columns(notification_log: { "sent" => { "due_soon:2020-01-01" => 3.years.ago.iso8601, "recent" => 1.day.ago.iso8601 } })

    reminders(Date.new(2026, 12, 4)).deliver!

    assert_equal [ "recent" ], @profile.reload.notification_log["sent"].keys
  end
end
