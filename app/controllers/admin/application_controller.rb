# All Administrate controllers inherit from this
# `Administrate::ApplicationController`, making it the ideal place to put
# authentication logic or other before_actions.
#
# If you want to add pagination or other controller-level concerns,
# you're free to overwrite the RESTful controller actions.
module Admin
  class ApplicationController < Administrate::ApplicationController
    set_current_tenant_by_subdomain(:account, :subdomain)
    before_action :authenticate_administrator
    # include Administrate::Punditize
    # before_action :can_administrate?

    private

    def authenticate_administrator
      unless current_tenant.account_owner == current_administrator || current_tenant.administrators.include?(current_administrator)
        redirect_to root_url, alert: 'Sorry You do not have enought privilege'
      end
    end

    # def can_administrate?
    #   unless ApplicationPolicy.new(current_administrator, nil).administrate?
    #     flash[:error] = 'Vous n\'êtes pas administrateur'
    #     redirect_to root_path
    #   end
    # end

    # Override this value to specify the number of elements to display at a time
    # on index pages. Defaults to 20.
    # def records_per_page
    #   params[:per_page] || 20
    # end
  end
end
