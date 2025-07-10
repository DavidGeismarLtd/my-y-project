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
class EntitiesProduct < ApplicationRecord
  include Tenantable
  belongs_to :entity
  belongs_to :product

  validates :entity_id, uniqueness: { scope: :product_id }
end
