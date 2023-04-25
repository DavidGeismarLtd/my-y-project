# == Schema Information
#
# Table name: rise_up_products_sessions
#
#  id                 :bigint           not null, primary key
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  account_id         :bigint           not null
#  product_id         :bigint           not null
#  rise_up_session_id :bigint           not null
#
# Indexes
#
#  index_rise_up_products_sessions_on_account_id          (account_id)
#  index_rise_up_products_sessions_on_product_id          (product_id)
#  index_rise_up_products_sessions_on_rise_up_session_id  (rise_up_session_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (rise_up_session_id => rise_up_sessions.id)
#
module RiseUp
  class ProductsSession < ApplicationRecord
    include Tenantable
    belongs_to :product
    belongs_to :rise_up_session, class_name: 'RiseUp::Session'
  end
end
