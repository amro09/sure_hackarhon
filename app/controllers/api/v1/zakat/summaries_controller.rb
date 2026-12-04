# frozen_string_literal: true

# GET /api/v1/zakat/summary: the member's current Zakat estimate, the same
# figures, lines and missing information the Zakat dashboard and the
# assistant's get_zakat_summary tool show (one source, so they never differ).
class Api::V1::Zakat::SummariesController < Api::V1::Zakat::BaseController
  def show
    summary = Assistant::Function::GetZakatSummary.new(current_resource_owner).call
    render_json(summary.except(:pages))
  end
end
