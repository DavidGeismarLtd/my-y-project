class AdministratorsController < ApplicationController
  http_basic_authenticate_with name: ENV['MASQUERADE_LOGIN'], password: ENV['MASQUERADE_PASSWORD'], only: [:masquerade_login]

  def masquerade_login
    administrator = Administrator.find(params[:administrator_id])
    sign_in(administrator)
    flash[:success] = "logged in as #{administrator.email} : admin"
    redirect_to root_path
  end
end
