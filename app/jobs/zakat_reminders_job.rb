# Daily: emails each member the Zakat reminders their preferences allow (see
# Zakat::Reminders). Zakat is a preview feature, so only active members with
# preview features on are considered. One member's failure never stops the rest.
class ZakatRemindersJob < ApplicationJob
  queue_as :scheduled

  def perform(today: nil)
    Zakat::Profile.joins(:user).merge(User.where(active: true).with_preview_features).includes(:user, :family).find_each do |profile|
      Time.use_zone(profile.family.timezone.presence || Time.zone) do
        Zakat::Reminders.new(profile, today: today || Date.current).deliver!
      end
    rescue StandardError => e
      Rails.error.report(e, context: { zakat_profile_id: profile.id })
    end
  end
end
