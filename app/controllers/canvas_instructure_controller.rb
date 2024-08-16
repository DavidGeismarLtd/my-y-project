class CanvasInstructureController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_locale

  def oauth_2_response
    if current_tenant.global_config.update(
      canvas_oauth_token: token_details[:access_token],
      canvas_instructure_refresh_token: token_details[:refresh_token]
    )
      flash[:notice] = 'Canvas Instructure OAuth 2.0 token successfully saved'
    else
      flash[:alert] = 'Canvas Instructure OAuth 2.0 token could not be saved'
    end
    redirect_to admin_root_path
  end

  private

  def token_details
    @token_details ||= current_tenant.lms_client.exchange_code_for_token(
      params['code'],
      Rails.application.routes.url_helpers.canvas_instructure_oauth_2_response_url(host: current_tenant.host)
    )
  end
end
