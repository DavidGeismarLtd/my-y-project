class AdministratorsController < ApplicationController
  def masquerade_login
    administrator = Administrator.find(params[:administrator_id])
    sign_in(administrator)
    flash[:success] = "logged in as #{administrator.email} : admin"
    redirect_to root_path
  end
end
