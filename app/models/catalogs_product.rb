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
end
