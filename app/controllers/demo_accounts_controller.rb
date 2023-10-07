# app/controllers/demo_accounts_controller.rb
class DemoAccountsController < ApplicationController
  before_action :authenticate

  def create
    if valid_payload?
      account = DemoAccountCreationService.call(demo_account_params)
      render json: { message: 'Demo account created successfully', account: }, status: :created
    else
      render json: { error: 'Invalid payload' }, status: :unprocessable_entity
    end
  end

  private

  def authenticate
    return if Rails.application.config.api_keys.include?(request.headers['API_KEY'])

    render json: { error: 'Unauthorized' }, status: :unauthorized
  end

  def valid_payload?
    # Add necessary validations for your payload
    params[:subdomain].present? &&
      params[:account_owner_email].present? &&
      params[:default_language_code].present? &&
      params[:default_currency_code].present? &&
      params[:lms_type].present? &&
      params[:enterprise_features].present?
    # ... other necessary validations
  end

  def demo_account_params
    params.permit(:subdomain, :account_owner_email, :default_language_code,
                  :default_currency_code, :lms_type, :enterprise_features,
                  :with_stripe_account, :with_lms_sync, :with_clearbit_company_domain)
  end
end
