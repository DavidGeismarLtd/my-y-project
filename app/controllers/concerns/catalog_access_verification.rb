module CatalogAccessVerification
  extend ActiveSupport::Concern

  included do
    before_action :authorize_catalog_access
  end

  private

  def authorize_catalog_access
    authenticate_user! if @catalog.access_type_private?
  end
end
