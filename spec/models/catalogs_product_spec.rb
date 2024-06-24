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

require 'rails_helper'

RSpec.describe CatalogsProduct, type: :model do
  describe 'associations' do
    it { should belong_to(:catalog) }
    it { should belong_to(:product) }
  end
end
