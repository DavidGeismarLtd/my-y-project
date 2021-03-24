class AppOptionsSubscription < ApplicationRecord
  belongs_to :app_option
  belongs_to :account
  scope :active, -> { where(status: 'active') }
end
