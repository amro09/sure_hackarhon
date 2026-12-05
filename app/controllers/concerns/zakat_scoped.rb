# Shared by every Zakat controller: the preview gate, and the signed-in
# member's own profile. Zakat data is never looked up by family, only through
# Current.user, so one member can never reach another's figures.
module ZakatScoped
  extend ActiveSupport::Concern

  included do
    before_action :require_preview_features!
    helper_method :zakat_profile
  end

  private
    def zakat_profile
      return @zakat_profile if defined?(@zakat_profile)

      @zakat_profile = Current.user&.zakat_profile
    end

    def require_zakat_profile!
      redirect_to new_zakat_profile_path, notice: t("zakat.shared.setup_first") unless zakat_profile
    end

    def zakat_breadcrumbs(*trail)
      [ [ t("breadcrumbs.home"), root_path ], [ t("breadcrumbs.zakat"), trail.any? ? zakat_path : nil ], *trail ]
    end
end
