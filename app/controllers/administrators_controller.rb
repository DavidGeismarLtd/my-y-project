class AdministratorsController < ApplicationController
  before_action :authenticate_super_admin!, only: %i[masquerade_login]

  def masquerade_login
    administrator = Administrator.find(params[:administrator_id])
    sign_in(administrator)
    flash[:success] = "logged in as #{administrator.email} : admin"
    redirect_to root_path
  end
end
