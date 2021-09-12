class UsersController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[masquerade_login]

  def show; end

  def masquerade_login
    authorize(User)
    user = User.find(params[:user_id])
    sign_in(user)
    flash[:success] = "logged in as #{user.email}"
    redirect_to root_path
  end
end
