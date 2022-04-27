class SingleSignOnController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  def create
    if current_or_guest_user.lms_email
      redirect_to SingleSignOn::RedirectService.redirect_url(
        current_or_guest_user,
        params[:lms_learning_item_global_id]
      )
    end
  end
end
