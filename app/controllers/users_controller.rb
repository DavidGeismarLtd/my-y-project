class UsersController < ApplicationController
  def show; end

  def masquerade_login
    authorize(User)
    user = User.find(params[:user_id])
    sign_in(user)
    flash[:success] = "logged in as #{user.email}"
    redirect_to root_path
  end
end
