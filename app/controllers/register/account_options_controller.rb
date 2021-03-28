module Register
  class AccountOptionsController < ApplicationController
    layout 'platform'
    skip_before_action :authenticate_user!

    def new
      @account_options = AccountOptions.new
    end
  end
end
