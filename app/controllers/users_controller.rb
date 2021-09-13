class UsersController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[masquerade_login]
  before_action :authenticate_super_admin!, only: %i[masquerade_login]

  def show; end

  def masquerade_login
    UserPolicy.new(current_super_admin, nil).masquerade_login?
    user = User.find(params[:user_id])
    sign_in(user)
    flash[:success] = "logged in as #{user.email}"
    redirect_to root_path
  end
end
