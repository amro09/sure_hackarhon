# The reminders a member's Zakat calls for today: the due date coming up, the
# Hawl complete, wealth crossing Nisab, missing information, and Zakat still
# unpaid after a saved yearly record. The dashboard shows them; the daily job
# emails the ones the member's preferences allow, each once, recording what it
# sent in the profile's notification_log.
#
# Emails carry no amounts, only what happened and a link back. Missing
# information is listed on the dashboard already, so it shows there once.
class Zakat::Reminders
  Alert = Data.define(:kind, :log_key, :params)

  PREFERENCES = {
    due_soon: :notify_due,
    hawl_complete: :notify_due,
    nisab_reached: :notify_nisab_changes,
    nisab_fell: :notify_nisab_changes,
    missing_info: :notify_missing_info,
    unpaid: :notify_unpaid
  }.freeze

  # Days after the Hawl ends before an unpaid yearly record is a reminder.
  UNPAID_GRACE_DAYS = 7
  # How long the dashboard keeps showing a recorded Nisab crossing.
  NISAB_ALERT_DAYS = 30
  # Sent keys older than this are dropped so the log stays small.
  LOG_RETENTION = 2.years

  attr_reader :profile, :today

  def initialize(profile, today: Date.current, dashboard: nil)
    @profile = profile
    @today = today
    @dashboard = dashboard
  end

  # Every reminder that applies today, whatever the email preferences.
  def alerts
    @alerts ||= [ hawl_alert, nisab_alert, missing_alert, unpaid_alert ].compact
  end

  # Reminders the member wants by email and has not been sent yet.
  def pending
    alerts.select { |alert| profile.public_send(PREFERENCES.fetch(alert.kind)) && !sent?(alert.log_key) }
  end

  # Emails the pending reminders in one message and records them. The row
  # lock keeps two overlapping runs from sending the same reminder twice.
  def deliver!
    profile.with_lock do
      @alerts = nil
      to_send = pending
      ZakatMailer.reminder(profile: profile, alerts: to_send).deliver_now if to_send.any?
      record!(to_send)
      to_send
    end
  end

  private
    def dashboard
      @dashboard ||= Zakat::Dashboard.new(profile, date: today)
    end

    def log
      profile.notification_log.to_h
    end

    def sent?(key)
      log.fetch("sent", {}).key?(key)
    end

    def record!(sent_alerts)
      sent = log.fetch("sent", {}).select { |_key, at| Time.zone.parse(at.to_s)&.after?(LOG_RETENTION.ago) }
      sent_alerts.each { |alert| sent[alert.log_key] = Time.current.iso8601 }

      new_log = log.merge("sent" => sent)
      above = dashboard.result.above_nisab
      unless above.nil? || above == log["nisab_above"]
        # A first reading below Nisab is a starting state, not a change.
        new_log["nisab_changed_on"] = today.iso8601 if above || log["nisab_above"] == true
        new_log["nisab_above"] = above
      end
      profile.update_columns(notification_log: new_log)
    end

    def hawl_alert
      hawl = dashboard.hawl
      case hawl.status
      when :due
        Alert.new(kind: :hawl_complete, log_key: "hawl_complete:#{hawl.end_on.iso8601}", params: { hijri: hawl.end_hijri.to_s, date: hawl.end_on })
      when :in_progress
        days = profile.reminder_days_before
        if days.positive? && hawl.days_left <= days
          Alert.new(kind: :due_soon, log_key: "due_soon:#{hawl.end_on.iso8601}", params: { hijri: hawl.end_hijri.to_s, date: hawl.end_on, count: hawl.days_left })
        end
      end
    end

    # A crossing is the current state against the one last recorded. Until
    # the job records it, the dashboard shows today's change; after, it shows
    # the recorded change for NISAB_ALERT_DAYS.
    def nisab_alert
      above = dashboard.result.above_nisab
      return nil if above.nil?

      recorded = log["nisab_above"]
      if above != recorded && (above || recorded == true)
        nisab_change(above, today)
      elsif !recorded.nil? && recorded_change_on && recorded_change_on > today - NISAB_ALERT_DAYS
        nisab_change(recorded, recorded_change_on)
      end
    end

    def recorded_change_on
      Date.iso8601(log["nisab_changed_on"].to_s)
    rescue Date::Error
      nil
    end

    def nisab_change(above, on)
      kind = above ? :nisab_reached : :nisab_fell
      Alert.new(kind: kind, log_key: "#{kind}:#{on.iso8601}", params: { date: on, hawl_started: dashboard.hawl.started? })
    end

    def missing_alert
      blocking = dashboard.missing.select(&:blocking)
      return nil if blocking.empty?

      digest = Digest::SHA256.hexdigest(blocking.map { |info| "#{info.key}:#{info.item_key}" }.sort.join("|")).first(16)
      Alert.new(kind: :missing_info, log_key: "missing_info:#{digest}", params: { count: blocking.size })
    end

    def unpaid_alert
      calculation = dashboard.hawl.last_calculation
      return nil unless calculation&.zakat_due&.positive?
      return nil if calculation.fully_paid? || today < calculation.hawl_end_on + UNPAID_GRACE_DAYS

      Alert.new(kind: :unpaid, log_key: "unpaid:#{calculation.id}", params: { hijri: calculation.hijri_label, date: calculation.hawl_end_on })
    end
end
