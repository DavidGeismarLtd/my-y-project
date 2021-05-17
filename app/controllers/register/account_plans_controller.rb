module Register
  class AccountPlansController < ApplicationController
    layout 'platform'
    skip_before_action :authenticate_user!
    skip_before_action :set_global_editables

    def new
      @account_plan = AccountPlan.new
    end

    def create
      if params[:register_account_plan].nil?
        flash[:alert] = I18n.t('register.errors.select_plan')
        @account_plan = AccountPlan.new
        render :new and return
      end

      @account_plan = AccountPlan.new(account_plan_params)

      if @account_plan.valid?

        # The values from the previous form step need to be
        # retrieved from the session store.
        session[:account_infos][:plan_id] = @account_plan.id
        redirect_to new_register_account_option_path
      else
        render :new
      end
    end

    private

    def account_plan_params
      params.require(:register_account_plan).permit(
        :id
      )
    end
  end
end
