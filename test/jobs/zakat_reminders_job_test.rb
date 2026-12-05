require "test_helper"

class ZakatRemindersJobTest < ActiveJob::TestCase
  include ActionMailer::TestHelper

  setup do
    @admin = users(:family_admin)
    @admin.update!(preferences: (@admin.preferences || {}).merge("preview_features_enabled" => true))
    @profile = zakat_profiles(:admin)
    ExchangeRate.stubs(:find_or_fetch_rate).returns(nil)
  end

  test "emails members whose Zakat falls due soon, once" do
    travel_to Date.new(2027, 2, 5) do
      assert_emails(1) { ZakatRemindersJob.perform_now }
      assert_no_emails { ZakatRemindersJob.perform_now }
    end
  end

  test "skips members without preview features" do
    @admin.update!(preferences: @admin.preferences.merge("preview_features_enabled" => false))

    travel_to Date.new(2027, 2, 5) do
      assert_no_emails { ZakatRemindersJob.perform_now }
    end
  end

  test "one member's failure does not stop the others" do
    member = users(:family_member)
    member.update!(preferences: (member.preferences || {}).merge("preview_features_enabled" => true))
    Zakat::Profile.create!(user: member, family: member.family, currency: "USD", methodology: "shafii", nisab_basis: "silver", hawl_start_on: Date.new(2026, 2, 18))
    calls = 0
    Zakat::Reminders.any_instance.stubs(:deliver!).with { calls += 1; raise "boom" if calls == 1; true }.returns([])
    Rails.error.expects(:report).once

    travel_to Date.new(2027, 2, 5) do
      ZakatRemindersJob.perform_now
    end

    assert_equal 2, calls
  end

  test "is scheduled daily" do
    entry = YAML.safe_load_file(Rails.root.join("config/schedule.yml"))["send_zakat_reminders"]

    assert_equal "ZakatRemindersJob", entry["class"]
    assert entry["active_job"]
  end
end
