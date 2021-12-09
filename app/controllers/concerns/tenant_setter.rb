module TenantSetter
  extend ActiveSupport::Concern
  included do
    set_current_tenant_through_filter
    before_action :set_current_tenant_by_subdomain_and_domain
  end
  def set_current_tenant_by_subdomain_and_domain
    current_account = Account.includes(:shops).find_by(
      domain: request.domain,
      subdomain: subdomain
    )
    redirect_to ENV['BASE_APP'] unless current_account

    set_current_tenant(current_account)
  end
end
