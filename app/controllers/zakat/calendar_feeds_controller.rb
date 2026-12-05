# The member's Zakat due date as an iCal feed calendar apps can subscribe to.
# Token-authenticated and sessionless, like the bills feed. It carries dates
# only, never amounts. Creating a new token revokes the old URL; destroying
# it revokes the feed.
class Zakat::CalendarFeedsController < ApplicationController
  include ZakatScoped

  skip_authentication only: :show
  skip_before_action :require_preview_features!, only: :show
  before_action :require_zakat_profile!, except: :show

  def show
    token = params[:token].to_s
    profile = token.present? && Zakat::Profile.find_by(calendar_feed_token: token)
    raise ActiveRecord::RecordNotFound unless profile && ActiveSupport::SecurityUtils.secure_compare(profile.calendar_feed_token, token)
    # Sessionless, so the gate reads the member the token names: opting out
    # of preview features stops the feed at once.
    raise ActiveRecord::RecordNotFound unless profile.user.active? && profile.user.preview_features_enabled?

    I18n.with_locale(profile.user.locale.presence || profile.family.locale.presence || I18n.default_locale) do
      render plain: to_ical(profile.hawl_tracker, profile.reminder_days_before), content_type: "text/calendar"
    end
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def create
    zakat_profile.regenerate_calendar_feed_token!
    redirect_to zakat_hawl_path, notice: t(".created")
  end

  def destroy
    zakat_profile.revoke_calendar_feed_token!
    redirect_to zakat_hawl_path, notice: t(".destroyed")
  end

  private
    def to_ical(hawl, reminder_days)
      event = if hawl.started?
        alarm = reminder_days.positive? ? <<~ALARM : ""
          BEGIN:VALARM
          ACTION:DISPLAY
          DESCRIPTION:#{escape_ical(t("zakat.calendar_feeds.feed.event", hijri: hawl.end_hijri.to_s))}
          TRIGGER:-P#{reminder_days}D
          END:VALARM
        ALARM
        <<~EVENT
          BEGIN:VEVENT
          UID:zakat-#{hawl.end_on.iso8601}@sure-zakat
          DTSTAMP:#{Time.current.utc.strftime("%Y%m%dT%H%M%SZ")}
          DTSTART;VALUE=DATE:#{hawl.end_on.strftime("%Y%m%d")}
          SUMMARY:#{escape_ical(t("zakat.calendar_feeds.feed.event", hijri: hawl.end_hijri.to_s))}
          DESCRIPTION:#{escape_ical(t("zakat.calendar_feeds.feed.description"))}
          #{alarm}END:VEVENT
        EVENT
      end

      <<~ICAL
        BEGIN:VCALENDAR
        VERSION:2.0
        PRODID:-//Sure//Zakat//EN
        X-WR-CALNAME:#{escape_ical(t("zakat.calendar_feeds.feed.calendar_name"))}
        #{event}END:VCALENDAR
      ICAL
    end

    def escape_ical(text)
      text.to_s.gsub("\\", "\\\\\\\\").gsub(",", "\\,").gsub(";", "\\;").gsub("\n", " ")
    end
end
