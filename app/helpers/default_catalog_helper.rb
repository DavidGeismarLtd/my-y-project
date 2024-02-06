module DefaultCatalogHelper
  def default_catalog_path
    send("#{current_tenant.default_catalog_entity.pluralize}_path", I18n.locale)
  end
end
