# when using it, you should define a specific method `detect_locale`
module PunditRescue
  extend ActiveSupport::Concern
  included do
    rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  end

  protected

  def user_not_authorized
    flash[:alert] = I18n.t('user_not_authorized')
    redirect_back(fallback_location: root_path)
  end
end
