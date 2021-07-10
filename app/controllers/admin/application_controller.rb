# All Administrate controllers inherit from this
# `Administrate::ApplicationController`, making it the ideal place to put
# authentication logic or other before_actions.
#
# If you want to add pagination or other controller-level concerns,
# you're free to overwrite the RESTful controller actions.
module Admin
  class UnauthorizedPlanError < StandardError; end
  # admin application controller
  class ApplicationController < Administrate::ApplicationController
    set_current_tenant_through_filter
    before_action :set_current_tenant_by_subdomain_and_domain
    around_action :set_locale
    before_action :authenticate_administrator
    rescue_from UnauthorizedPlanError, with: :upgrade_plan_error

    private

    def current_shop
      current_tenant.shops.first
    end

    def set_locale(&action)
      I18n.with_locale(
        current_shop.locale,
        &action
      )
    end

    def authenticate_administrator
      unless current_tenant.account_owner == current_administrator || current_tenant.administrators.include?(current_administrator)
        redirect_to root_url, alert: "Vous n'avez pas les droits d'accès"
      end
    end

    def set_current_tenant_by_subdomain_and_domain
      current_account = Account.find_by(
        domain: request.domain,
        subdomain: subdomain
      )
      set_current_tenant(current_account)
    end

    def subdomain
      request.subdomain.present? ? request.subdomain : nil
    end

    def upgrade_plan_error
      flash[:alert] = 'Vous devez mettre à jour votre plan pour accéder à cette fonctionnalité'
      redirect_to(request.referrer || admin_root_path)
    end

    def lms_test_account?
      current_tenant.subdomain == 'demo' &&
        current_tenant.domain == 'yunoo.io'
    end

    # Override this value to specify the number of elements to display at a time
    # on index pages. Defaults to 20.
    # def records_per_page
    #   params[:per_page] || 20
    # end
  end
end
