class PlansSubscription < ApplicationRecord
  belongs_to :plan
  belongs_to :account
  scope :active, -> { where(status: 'active') }
end
