module Register
  class AccountOptionsController < ApplicationController
    layout 'platform'
    skip_before_action :authenticate_user!
    skip_before_action :set_global_editables

    def new
      @account_options = AccountOptions.new
    end
  end
end
