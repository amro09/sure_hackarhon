class ZakatMailer < ApplicationMailer
  helper ZakatHelper

  def reminder(profile:, alerts:)
    @profile = profile
    @alerts = alerts
    @user = profile.user
    @zakat_url = zakat_url

    I18n.with_locale(@user.locale.presence || profile.family.locale.presence || I18n.default_locale) do
      mail(to: @user.email, subject: t(".subject", count: alerts.size, product_name: product_name))
    end
  end
end
