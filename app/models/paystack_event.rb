# == Schema Information
#
# Table name: paystack_events
#
#  id                :bigint           not null, primary key
#  data              :jsonb            not null
#  processed_at      :datetime
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint           not null
#  invoice_id        :bigint
#  paystack_event_id :string
#  registration_id   :bigint
#  subscription_id   :bigint
#
# Indexes
#
#  index_paystack_events_on_account_id         (account_id)
#  index_paystack_events_on_invoice_id         (invoice_id)
#  index_paystack_events_on_paystack_event_id  (paystack_event_id) UNIQUE
#  index_paystack_events_on_registration_id    (registration_id)
#  index_paystack_events_on_subscription_id    (subscription_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (registration_id => registrations.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
class PaystackEvent < ApplicationRecord
  include Tenantable
  # associations
  has_one :payment_transaction
  belongs_to :subscription, optional: true
  belongs_to :invoice, optional: true
  # check if necessary 
  # has_many :access_histories, dependent: :destroy
  has_many :registrations, through: :access_histories
  # validations
  validates :paystack_event_id, uniqueness: true
end
