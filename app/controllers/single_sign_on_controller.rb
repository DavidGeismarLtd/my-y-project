class SingleSignOnController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  def create
    return unless current_user.lms_email

    redirect_to(lms_learning_item_url, allow_other_host: true)
  end

  private

  def lms_learning_item_url
    SingleSignOn::RedirectService.redirect_url(
      current_user,
      params[:lms_learning_item_global_id]
    )
  end
end
