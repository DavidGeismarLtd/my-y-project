# == Schema Information
#
# Table name: organization_credits
#
#  id                     :bigint           not null, primary key
#  canceled_at            :datetime
#  status                 :string           default("valid")
#  used_at                :datetime
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#  account_id             :bigint
#  cancelation_event_id   :bigint
#  organization_id        :bigint
#  payment_transaction_id :bigint
#  product_id             :bigint
#  subscription_id        :bigint
#  user_id                :bigint
#
# Indexes
#
#  index_organization_credits_on_account_id              (account_id)
#  index_organization_credits_on_cancelation_event_id    (cancelation_event_id)
#  index_organization_credits_on_organization_id         (organization_id)
#  index_organization_credits_on_payment_transaction_id  (payment_transaction_id)
#  index_organization_credits_on_product_id              (product_id)
#  index_organization_credits_on_subscription_id         (subscription_id)
#  index_organization_credits_on_user_id                 (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (cancelation_event_id => stripe_events.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
class OrganizationCredit < ApplicationRecord
  include Tenantable
  # asscociations
  belongs_to :organization
  belongs_to :product
  has_one :registration
  belongs_to :payment_transaction, optional: true
  belongs_to :subscription, optional: true
  belongs_to :cancelation_event, class_name: 'StripeEvent', optional: true
  # enums
  enum status: { valid: 'valid', used: 'used', canceled: 'canceled', paused: 'paused' },
       _prefix: :status
end
