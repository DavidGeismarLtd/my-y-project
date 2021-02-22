class Price < ApplicationRecord
  include StripeResource::Price
  belongs_to :product
end
