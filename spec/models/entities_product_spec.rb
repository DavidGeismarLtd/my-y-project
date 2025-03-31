# == Schema Information
#
# Table name: entities_products
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  entity_id  :bigint
#  product_id :bigint
#
# Indexes
#
#  index_entities_products_on_account_id                (account_id)
#  index_entities_products_on_entity_id                 (entity_id)
#  index_entities_products_on_entity_id_and_product_id  (entity_id,product_id) UNIQUE
#  index_entities_products_on_product_id                (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
require 'rails_helper'

RSpec.describe EntitiesProduct, type: :model do
  pending "add some examples to (or delete) #{__FILE__}"
end
