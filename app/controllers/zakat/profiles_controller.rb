class Zakat::ProfilesController < ApplicationController
  include ZakatScoped

  before_action :redirect_existing_profile, only: %i[new create]
  before_action :require_zakat_profile!, only: %i[edit update]

  def new
    @profile = Zakat::Profile.build_for(Current.user)
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end

  def create
    @profile = Zakat::Profile.build_for(Current.user)
    @profile.assign_attributes(profile_params)

    if @profile.save
      redirect_to zakat_path, notice: t(".created")
    else
      @breadcrumbs = zakat_breadcrumbs([ t("zakat.profiles.new.title"), nil ])
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @profile = zakat_profile
    @breadcrumbs = zakat_breadcrumbs([ t(".title"), nil ])
  end

  def update
    @profile = zakat_profile

    if @profile.update(profile_params)
      redirect_to zakat_path, notice: t(".updated")
    else
      @breadcrumbs = zakat_breadcrumbs([ t("zakat.profiles.edit.title"), nil ])
      render :edit, status: :unprocessable_entity
    end
  end

  private
    def redirect_existing_profile
      redirect_to edit_zakat_profile_path if zakat_profile
    end

    def profile_params
      permitted = params.require(:zakat_profile).permit(
        :methodology, :custom_base_methodology, :nisab_basis, :currency, :hawl_start_on,
        :manual_gold_price_per_gram, :manual_silver_price_per_gram, :manual_prices_on,
        :notify_due, :notify_missing_info, :notify_nisab_changes, :notify_unpaid, :reminder_days_before,
        rule_overrides: Zakat::Rulebook.current.rule_keys,
        scholar_choices: Zakat::SCHOLAR_CHOICES.keys
      )
      permitted[:rule_overrides] = permitted[:rule_overrides].to_h.compact_blank if permitted.key?(:rule_overrides)
      permitted[:scholar_choices] = permitted[:scholar_choices].to_h.compact_blank if permitted.key?(:scholar_choices)
      permitted
    end
end
