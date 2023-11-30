class AccountsController < ApplicationController
  skip_before_action :authenticate_user!

  def new
    @form = Form.unscoped.find_by_name('registration_form')
  end

  def validate_email
    email_taken = AccountOwner.unscoped.exists?(email: params[:account][:email])
    render json: { isValid: !email_taken }
  end

  def validate_subdomain
    subdomain_taken = Account.unscoped.exists?(subdomain: params[:account][:subdomain])
    render json: { isValid: !subdomain_taken }
  end

  def create

  end
end