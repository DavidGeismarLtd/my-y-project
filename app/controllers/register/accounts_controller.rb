module Register
  class AccountsController < ApplicationController
    layout 'platform'
    skip_before_action :authenticate_user!
    skip_before_action :set_global_editables
    # skip_before_action :authenticate_administrator!

    def new
      @account = Account.new
      @administrator = Administrator.new
    end

    def create
      @account = Account.find_by(subdomain: account_params[:subdomain]) || Account.new(account_params)
      plan = Plan.find_by(plan_params)
      website_option = AppOption.find_by(id: app_option_params[:app_options])
      return unless plan

      if @account.active_plan
        flash[:error] = 'Vous avez déjà un plan actif, pour upgrader, rendez vous dans votre panel admin'
        redirect_to '/register/new'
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
            success_redirect_url: "#{ENV['GC_SUCCESS_URL']}?plan_id=#{plan.id}&account_id=#{@account.id}&option_id=#{website_option&.id}",
            prefilled_customer: {
              email: @account.email
            }
          }
        )
        redirect_to redirect_flow.redirect_url

      else
        flash[:error] = @account.errors.full_messages.join('</br>').to_s
        redirect_to '/register/new'
      end
    end

    def account_params
      {
        name: session[:account_infos]['name'],
        subdomain: session[:account_infos]['subdomain'],
        email: session[:account_infos]['email']
      }
    end

    def plan_params
      {
        id: session[:account_infos]['plan_id']
      }
    end

    def app_option_params
      params.require(:register_account_options).permit(
        app_options: []
      )
    end
  end
end
