# == Schema Information
#
# Table name: organization_credits
#
#  id                                   :bigint           not null, primary key
#  absolute_expiration_date             :date
#  canceled_at                          :datetime
#  expired_at                           :datetime
#  relative_expiration_duration_in_days :integer
#  status                               :string           default("valid")
#  swappable                            :boolean          default(FALSE), not null
#  used_at                              :datetime
#  created_at                           :datetime         not null
#  updated_at                           :datetime         not null
#  account_id                           :bigint           not null
#  cancelation_event_id                 :bigint
#  invoice_id                           :bigint
#  organization_id                      :bigint           not null
#  payment_transaction_id               :bigint
#  product_id                           :bigint
#  registration_id                      :bigint
#  subscription_id                      :bigint
#
# Indexes
#
#  index_organization_credits_on_account_id              (account_id)
#  index_organization_credits_on_cancelation_event_id    (cancelation_event_id)
#  index_organization_credits_on_invoice_id              (invoice_id)
#  index_organization_credits_on_organization_id         (organization_id)
#  index_organization_credits_on_payment_transaction_id  (payment_transaction_id)
#  index_organization_credits_on_product_id              (product_id)
#  index_organization_credits_on_registration_id         (registration_id)
#  index_organization_credits_on_subscription_id         (subscription_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (cancelation_event_id => stripe_events.id)
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (product_id => products.id)
#  fk_rails_...  (registration_id => registrations.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#
class OrganizationCredit < ApplicationRecord
  include Tenantable
  # asscociations
  belongs_to :organization
  belongs_to :product, optional: true
  has_one :registration
  belongs_to :payment_transaction, optional: true
  belongs_to :subscription, optional: true
  belongs_to :cancelation_event, class_name: 'StripeEvent', optional: true
  belongs_to :invoice, optional: true
  # enums
  enum status: { valid: 'valid', used: 'used', canceled: 'canceled', paused: 'paused', expired: 'expired' },
       _prefix: :status
  enum kind: { universal: 'universal', product: 'product' }, _prefix: :kind

  # can't have both relative and absolute expiration on create
  validate :relative_expiration_duration_in_days_xor_absolute_expiration_date, on: :create

  # after create set the absolute expiration date if relative expiration in days is present
  before_create :set_absolute_expiration_date, if: :relative_expiration_duration_in_days?

  def set_absolute_expiration_date
    self.absolute_expiration_date = Time.zone.now + relative_expiration_duration_in_days.days
  end

  def relative_expiration_duration_in_days?
    relative_expiration_duration_in_days.present?
  end

  def expire!
    update(status: 'expired', expired_at: Time.zone.now)
  end

  def relative_expiration_duration_in_days_xor_absolute_expiration_date
    return unless relative_expiration_duration_in_days.present? && absolute_expiration_date.present?

    errors.add(:base, "can't have both relative and absolute expiration on create")
  end
end
