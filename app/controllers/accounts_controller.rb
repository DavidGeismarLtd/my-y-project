class AccountsController < ApplicationController
  skip_before_action :authenticate_user!
  # skip_before_action :authenticate_administrator!

  def new
    @account = Account.new
    @administrator = Administrator.new
  end

  def create
    account = Account.new(account_params)
    plan = Plan.find(plan_params[:plan_id])
    if account.save
      session[:plan_id] = plan.id
      session[:account_id] = account.id
      client = GoCardlessPro::Client.new(
        access_token: ENV['GC_ACCESS_TOKEN'],
        environment: :sandbox
      )
      redirect_flow = client.redirect_flows.create(
        params: {
          description: "Plan sélectionné: #{plan.name}",
          session_token: 'dummy_session_token',
          success_redirect_url: 'http://ecommerce-premium.eu.ngrok.io/subscriptions/success',
          prefilled_customer: {
            email: account.email
          }
        }
      )
      redirect_to redirect_flow.redirect_url
    end
  end

  def plan_params
    params.require(:account)
          .permit(
            :plan_id
          )
  end

  def account_params
    params.require(:account)
          .permit(
            :name,
            :subdomain,
            :email
          )
  end
end
