class SingleSignOnController < ApplicationController
  before_action :authenticate_user!

  def create
    redirect_to SingleSignOn::RedirectService.redirect_url(
      current_user
    )
  end
end
