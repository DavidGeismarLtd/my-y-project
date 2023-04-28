# == Schema Information
#
# Table name: stripe_events
#
#  id              :bigint           not null, primary key
#  data            :jsonb            not null
#  processed_at    :datetime
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  account_id      :bigint           not null
#  registration_id :bigint
#  stripe_event_id :string
#
# Indexes
#
#  index_stripe_events_on_account_id       (account_id)
#  index_stripe_events_on_data             (data) USING gin
#  index_stripe_events_on_registration_id  (registration_id)
#  index_stripe_events_on_stripe_event_id  (stripe_event_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (registration_id => registrations.id)
#
class StripeEvent < ApplicationRecord
  include Tenantable
  # associations
  has_one :payment_transaction
  has_one :registration
  # validations
  validates :stripe_event_id, uniqueness: true
  belongs_to :registration, optional: true
end
