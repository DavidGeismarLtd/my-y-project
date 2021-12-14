class SingleSignOnController < ApplicationController
  before_action :authenticate_user!

  def create
    redirect_to SingleSignOn::RedirectService.redirect_url(
      current_user,
      params[:lms_session_id]
    )
  end
end
