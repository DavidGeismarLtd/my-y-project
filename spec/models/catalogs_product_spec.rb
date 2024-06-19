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
# spec/models/catalogs_product_spec.rb

require 'rails_helper'

RSpec.describe CatalogsProduct, type: :model do
  describe 'associations' do
    it { should belong_to(:catalog) }
    it { should belong_to(:product) }
  end
end
