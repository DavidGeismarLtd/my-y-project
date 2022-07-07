class Refund < ApplicationRecord
  include Learnable
  acts_as_tenant(:account)
  belongs_to :user
  belongs_to :account
  belongs_to :product, optional: true
  belongs_to :payment_transaction, optional: true
end
