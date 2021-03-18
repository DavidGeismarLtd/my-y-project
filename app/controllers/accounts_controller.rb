class AccountsController < ApplicationController
  skip_before_action :authenticate_user!
  # skip_before_action :authenticate_administrator!

  def new
    @account = Account.new
  end

  def create
    account = Account.new(account_params)
    if account.save
      account.create_page_and_fields
      # redirect_to account.subdomain
    end
  end

  def account_params
    params.require(:account)
          .permit(
            :name,
            :subdomain,
            :plan
          )
  end
end
