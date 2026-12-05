# frozen_string_literal: true

# Shared by the /api/v1/zakat endpoints. Zakat is a preview feature and per
# member: every endpoint reads only the calling user's own Zakat profile,
# never another member's, whatever family they share.
class Api::V1::Zakat::BaseController < Api::V1::BaseController
  before_action -> { authorize_scope!(:read) }
  before_action :require_zakat_preview!
  before_action :require_zakat_profile!

  private
    def zakat_profile
      @zakat_profile ||= current_resource_owner.zakat_profile
    end

    def require_zakat_preview!
      return if current_resource_owner.preview_features_enabled?

      render_json({ error: "feature_disabled", message: "Zakat is a preview feature. Turn on preview features in Settings first." }, status: :forbidden)
    end

    def require_zakat_profile!
      return if zakat_profile

      render_json({ error: "zakat_not_set_up", message: "Open Zakat in Sure and choose a methodology and Nisab basis first." }, status: :not_found)
    end

    # Writes need the read_write scope and are refused for guests, as for
    # every other API write.
    def require_zakat_write!
      authorize_scope!(:write) && reject_guest_writes!
    end

    def decimal(value)
      value&.to_d&.to_s("F")
    end

    def validation_failed(record)
      render_validation_error(record.errors.full_messages.to_sentence, record.errors.full_messages)
    end
end
