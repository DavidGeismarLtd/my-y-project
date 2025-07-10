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
#  invoice_id      :bigint
#  registration_id :bigint
#  stripe_event_id :string
#  subscription_id :bigint
#
# Indexes
#
#  index_stripe_events_on_account_id       (account_id)
#  index_stripe_events_on_data             (data) USING gin
#  index_stripe_events_on_invoice_id       (invoice_id)
#  index_stripe_events_on_registration_id  (registration_id)
#  index_stripe_events_on_stripe_event_id  (stripe_event_id) UNIQUE
#  index_stripe_events_on_subscription_id  (subscription_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (registration_id => registrations.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
class StripeEvent < ApplicationRecord
  include Tenantable
  # associations
  has_one :payment_transaction, dependent: :nullify
  belongs_to :subscription, optional: true
  belongs_to :invoice, optional: true
  has_many :access_histories, dependent: :destroy
  has_many :registrations, through: :access_histories
  has_many :organization_credits, foreign_key: :cancelation_event_id, dependent: :destroy
  # validations
  validates :stripe_event_id, uniqueness: true
end
