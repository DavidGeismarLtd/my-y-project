# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include Pundit
  before_action :authenticate_user!
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    flash[:error] = "Vous n'êtes pas authorisé a accéder à cette page"
    redirect_to(request.referrer || root_path)
  end

  def after_sign_in_path_for(resource)
    stored_location_for(resource) || root_path
  end
end
