module DefaultCatalogHelper
  def default_catalog_path
    if current_tenant.default_catalog_entity_product?
      catalog_path(I18n.locale, current_tenant.default_catalog)
    else
      send("#{current_tenant.default_catalog_entity.pluralize}_path", I18n.locale)
    end
  end
end
