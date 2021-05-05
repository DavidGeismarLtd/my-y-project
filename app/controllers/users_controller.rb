class UsersController < ApplicationController
  before_action :set_user, only: [:show]
  http_basic_authenticate_with name: ENV['MASQUERADE_LOGIN'], password: ENV['MASQUERADE_PASSWORD'], only: [:masquerade_login]

  def show; end

  def masquerade_login
    user = User.find(params[:user_id])
    sign_in(user)
    flash[:success] = "logged in as #{user.email}"
    redirect_to root_path
  end

  private

  def set_user
    @user = current_user
  end
end
