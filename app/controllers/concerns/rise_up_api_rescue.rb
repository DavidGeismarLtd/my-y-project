# when using it, you should define a specific method `detect_locale`
module RiseUpApiRescue
  extend ActiveSupport::Concern
  included do
    rescue_from ::RiseUp::ExpiredTokenError, with: :authenticate_rise_up_client
  end

  protected

  def authenticate_rise_up_client
    current_tenant.global_config.update(rise_up_access_token_details: nil)
    LearningManagementSystems::RiseUp::ClientService.call(global_config: current_tenant.global_config)
  end
end
