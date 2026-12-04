require "test_helper"

class ZakatMailerTest < ActionMailer::TestCase
  setup do
    @profile = zakat_profiles(:admin)
  end

  test "a reminder lists each alert without amounts and links back" do
    alerts = [
      Zakat::Reminders::Alert.new(kind: :due_soon, log_key: "due_soon:2027-02-08", params: { hijri: "1 Ramadan 1448 AH", date: Date.new(2027, 2, 8), count: 7 }),
      Zakat::Reminders::Alert.new(kind: :missing_info, log_key: "missing_info:abc", params: { count: 2 })
    ]

    email = ZakatMailer.reminder(profile: @profile, alerts: alerts)

    assert_emails(1) { email.deliver_now }
    assert_equal [ @profile.user.email ], email.to
    assert_match "2 Zakat reminders", email.subject
    body = email.text_part.body.to_s
    assert_match I18n.t("zakat.reminders.due_soon.title"), body
    assert_match "1 Ramadan 1448 AH", body
    assert_match I18n.t("zakat.reminders.missing_info.title", count: 2), body
    assert_match "http://example.com/zakat", body
    assert_match I18n.t("zakat.shared.disclaimer").squish.first(40), body.squish
    assert_no_match(/\$|USD/, body)
    assert_match I18n.t("zakat.reminders.due_soon.title"), email.html_part.body.to_s
  end
end
