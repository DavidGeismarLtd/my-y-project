# == Schema Information
#
# Table name: groups_products
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  group_id   :bigint           not null
#  product_id :bigint           not null
#
# Indexes
#
#  index_groups_products_on_account_id  (account_id)
#  index_groups_products_on_group_id    (group_id)
#  index_groups_products_on_product_id  (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (group_id => groups.id)
#  fk_rails_...  (product_id => products.id)
#
class GroupsProduct < ApplicationRecord
  include Tenantable
  belongs_to :group
  belongs_to :product

  def present_group_name
    group.name
  end
end
