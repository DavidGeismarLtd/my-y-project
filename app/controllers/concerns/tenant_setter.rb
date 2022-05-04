module TenantSetter
  extend ActiveSupport::Concern
  included do
    set_current_tenant_through_filter
    before_action :set_current_tenant_by_subdomain_and_domain
  end
  def set_current_tenant_by_subdomain_and_domain
    puts("------------------#{request.domain}-----------------------")
    puts("------------------#{subdomain}-----------------------")
    current_account = Account.includes(:shop).find_by(
      domain: request.domain,
      subdomain: subdomain
    )
    redirect_to ENV['BASE_APP'] unless current_account

    set_current_tenant(current_account)
  end
end
