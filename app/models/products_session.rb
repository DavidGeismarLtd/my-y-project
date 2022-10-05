class ProductsSession < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :product
  belongs_to :session
end
