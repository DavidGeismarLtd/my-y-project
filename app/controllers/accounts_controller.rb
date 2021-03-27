class AccountsController < ApplicationController
  layout 'platform'
  skip_before_action :authenticate_user!
  # skip_before_action :authenticate_administrator!

  def new
    @account = Account.new
    @administrator = Administrator.new
  end

  def create
    @account = Account.find_by(subdomain: account_params[:subdomain]) || Account.new(account_params)
    plan = Plan.find_by(id: plan_params[:plan_id])
    website_option = AppOption.find(params[:app_option]) if params[:app_option]
    return unless plan

    if @account.active_plan
      flash[:error] = 'Vous avez déjà un plan actif, pour upgrader, rendez vous dans votre panel admin'
      render 'new'
    end

    if @account.save
      client = GoCardlessPro::Client.new(
        access_token: ENV['GC_ACCESS_TOKEN'],
        environment: :sandbox
      )
      redirect_flow = client.redirect_flows.create(
        params: {
          description: "Plan sélectionné: #{plan.name}",
          session_token: "plan-#{plan.id}-account-#{@account.id}",
          success_redirect_url: "http://ecommerce-premium.eu.ngrok.io/subscriptions/success?plan_id=#{plan.id}&account_id=#{@account.id}&option_id=#{website_option&.id}",
          prefilled_customer: {
            email: @account.email
          }
        }
      )
      redirect_to redirect_flow.redirect_url

    else
      flash[:error] = @account.errors.full_messages.join('</br>').to_s
      render 'new'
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
