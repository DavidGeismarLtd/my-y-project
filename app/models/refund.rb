# == Schema Information
#
# Table name: refunds
#
#  id                     :bigint           not null, primary key
#  learning_item_type     :string
#  stripe_refund          :jsonb            not null
#  account_id             :bigint           not null
#  learning_item_id       :bigint
#  payment_transaction_id :bigint           not null
#  product_id             :bigint           not null
#  user_id                :bigint           not null
#
# Indexes
#
#  index_refunds_on_account_id              (account_id)
#  index_refunds_on_learning_item           (learning_item_type,learning_item_id)
#  index_refunds_on_payment_transaction_id  (payment_transaction_id)
#  index_refunds_on_product_id              (product_id)
#  index_refunds_on_user_id                 (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (user_id => users.id)
#
class Refund < ApplicationRecord
  include Learnable
  acts_as_tenant(:account)
  belongs_to :user
  belongs_to :account
  belongs_to :product, optional: true
  belongs_to :payment_transaction, optional: true
end
