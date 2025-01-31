module CatalogScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_catalog
  end

  private

  def set_catalog
    @catalog = if params[:catalog_id]
                 Catalog.friendly.find(params[:catalog_id])
               else
                 Catalog.find_by(is_default: true)
               end
  end
end
