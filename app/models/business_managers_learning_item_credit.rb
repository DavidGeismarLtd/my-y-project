# == Schema Information
#
# Table name: business_managers_learning_item_credits
#
#  id                     :bigint           not null, primary key
#  learning_item_type     :string
#  status                 :string           default("valid")
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  learning_item_id       :bigint
#  payment_transaction_id :bigint
#  product_id             :bigint
#  user_id                :bigint
#
# Indexes
#
#  credit_payment_transaction                                   (payment_transaction_id)
#  index_business_managers_learning_item_credits_on_product_id  (product_id)
#  index_business_managers_learning_item_credits_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#
class BusinessManagersLearningItemCredit < ApplicationRecord
  include Learnable
  belongs_to :business_manager, foreign_key: :user_id
  belongs_to :product
  belongs_to :payment_transaction
end
