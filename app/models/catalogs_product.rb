# == Schema Information
#
# Table name: catalogs_products
#
#  id         :bigint           not null, primary key
#  account_id :bigint           not null
#  catalog_id :bigint
#  product_id :bigint
#
# Indexes
#
#  index_catalogs_products_on_catalog_id  (catalog_id)
#  index_catalogs_products_on_product_id  (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class CatalogsProduct < ActiveRecord::Base
  include Tenantable
  belongs_to :catalog
  belongs_to :product

  before_destroy :reset_cache
  after_save :reset_cache

  def reset_cache
    catalog_id = catalog.id
    Rails.logger.debug { "Resetting cache for catalog #{catalog_id}" }

    begin
      Rails.cache.delete_matched("views/catalogs/#{catalog_id}-*")
      Rails.cache.delete_matched("*catalogs/#{catalog_id}*")
    rescue StandardError => e
      Rails.logger.error { "Failed to reset cache for catalog #{catalog_id}: #{e.message}" }
    end
  end
end
