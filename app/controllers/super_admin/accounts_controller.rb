module SuperAdmin
  class AccountsController < ApplicationController
    before_action :set_account, only: %i[show edit update]
    def index
      authorize(:super_admin_dashboard, :index?)
      @accounts = Account.all
    end

    def edit
      authorize(:super_admin_dashboard, :edit?)
    end

    def update
      authorize(:super_admin_dashboard, :update?)
      if @account.update(account_params)
        flash[:success] = 'Account successfully updated'
        redirect_to super_admin_accounts_path(@account)
      else
        render :edit
      end
    end

    # def destroy
    #   @account.destroy
    #   flash[:success] = 'Account successfully destroyed'
    #   redirect_to super_admin_accounts_path
    # end

    private

    def set_account
      @account = Account.find(params[:id])
    end

    def account_params
      params.require(:account).permit(
        :subdomain,
        :domain,
        :email,
        :stripe_payment_mode,
        payment_config: {}
      )
    end
  end
end
