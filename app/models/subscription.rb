class Subscription < ApplicationRecord
  include Tenantable
  # associations
  has_many :stripe_events, dependent: :destroy
  has_many :registrations, dependent: :nullify
  # validations
  validates :stripe_id, presence: true, uniqueness: true
end
