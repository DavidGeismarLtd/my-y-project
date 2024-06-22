# == Schema Information
#
# Table name: catalogs_products
#
#  catalog_id :bigint
#  product_id :bigint
#
# Indexes
#
#  index_catalogs_products_on_catalog_id  (catalog_id)
#  index_catalogs_products_on_product_id  (product_id)
#
class CatalogsProduct < ActiveRecord::Base
  belongs_to :catalog
  belongs_to :product

  after_commit :reset_cache

  def reset_cache
    Rails.cache.delete_matched("*products/#{product_id}*")
    Rails.cache.delete_matched("*product_id=#{product_id}/*")
    Rails.cache.delete_matched("*accounts/#{account_id}*filter_product*")
  end
end
