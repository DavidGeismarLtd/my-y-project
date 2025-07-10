module SkipTenantSetter
  extend ActiveSupport::Concern

  included do
    skip_before_action :reset_direct_checkout_session
    skip_before_action :set_global_editables
    skip_before_action :set_currency
    skip_before_action :redirect_to_maintenance_path_if_maintenance_mode?
    skip_before_action :set_current_tenant_by_subdomain_and_domain
    skip_before_action :set_locale
  end
end
