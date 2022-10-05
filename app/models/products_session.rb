# == Schema Information
#
# Table name: products_sessions
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint
#  product_id :bigint
#  session_id :bigint
#
# Indexes
#
#  index_products_sessions_on_account_id  (account_id)
#  index_products_sessions_on_product_id  (product_id)
#  index_products_sessions_on_session_id  (session_id)
#
class ProductsSession < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :product
  belongs_to :session
end
