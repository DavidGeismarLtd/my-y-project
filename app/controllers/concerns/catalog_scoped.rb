module CatalogScoped
  extend ActiveSupport::Concern
  TENANT_WITHOUT_CATALOGS_SUBDOMAIN = %w[app api].freeze
  EXCLUDED_CONTROLLERS= %w[assets].freeze
  included do
    before_action :set_catalog
  end

  private

  def set_catalog

    return if tenant_has_no_catalogs? || EXCLUDED_CONTROLLERS.include?(controller_name)

    @catalog = if params[:catalog_id]
                 Catalog.friendly.find(params[:catalog_id])
               else
                 current_tenant.default_catalog
               end
  end

  # tenant without catalogs have TENANT_WITHOUT_CATALOGS_SUBDOMAIN and yunoo.io domain
  def tenant_has_no_catalogs?
    TENANT_WITHOUT_CATALOGS_SUBDOMAIN.include?(request.subdomain) && request.domain == ENV['APP_DOMAIN']
  end
end
