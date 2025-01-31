module CatalogScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_catalog
    before_action :authorize_catalog_access
  end

  private

  def set_catalog
    @catalog = if params[:catalog_id]
                 Catalog.friendly.find(params[:catalog_id])
               else
                 Catalog.find_by(is_default: true)
               end
  end

  def authorize_catalog_access
    authenticate_user! if @catalog.access_type_private?
  end
end
