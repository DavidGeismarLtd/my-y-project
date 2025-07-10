# == Schema Information
#
# Table name: rise_up_products_session_groups
#
#  id                       :bigint           not null, primary key
#  account_id               :bigint           not null
#  product_id               :bigint           not null
#  rise_up_session_group_id :bigint           not null
#
# Indexes
#
#  index_rise_up_products_session_groups_on_account_id              (account_id)
#  index_rise_up_products_session_groups_on_product_id              (product_id)
#  index_table_rise_up_products_session_groups_on_session_group_id  (rise_up_session_group_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (rise_up_session_group_id => rise_up_session_groups.id)
#
module RiseUp
  class ProductsSessionGroup < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :session_group, foreign_key: 'rise_up_session_group_id', class_name: 'RiseUp::SessionGroup'
  end
end
