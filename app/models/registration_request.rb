# == Schema Information
#
# Table name: registration_requests
#
#  id                       :bigint           not null, primary key
#  billable_kind            :string           default("individual")
#  billable_type            :string
#  data                     :jsonb            not null
#  rejection_reason         :text
#  status                   :string           default("pending"), not null
#  stripe_payment_link_data :jsonb
#  created_at               :datetime         not null
#  updated_at               :datetime         not null
#  account_id               :bigint           not null
#  billable_id              :integer
#  organization_id          :bigint
#  user_id                  :bigint           not null
#
# Indexes
#
#  index_registration_requests_on_account_id                     (account_id)
#  index_registration_requests_on_billable_id_and_billable_type  (billable_id,billable_type)
#  index_registration_requests_on_organization_id                (organization_id)
#  index_registration_requests_on_user_id                        (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (organization_id => organizations.id)
#  fk_rails_...  (user_id => users.id)
#
class InconsistentStripePaymentModeError < StandardError; end
class MissingStripePriceId < StandardError; end
class RegistrationRequest < ApplicationRecord
  include Tenantable
  include LineItemableSupport

  has_many_attached :documents


  belongs_to :billable, polymorphic: true
  belongs_to :user
  has_many :registrations, dependent: :destroy

  enum billable_kind: { individual: 'individual', company: 'company' }, _prefix: true

  enum status: {
    pending: 'pending',
    approved: 'approved',
    rejected: 'rejected',
    approved_subject_to_payment: 'approved_subject_to_payment',
    payment_completed: 'payment_completed',
  }, _prefix: true

  present_select_options(:status, :billable_kinds)

  def to_deliverable_full_name
    "#{user.first_name} #{user.last_name}"
  end

  def status_accesses_unlocked?
    status.in?(%w[approved payment_completed])
  end

  def purchasable?
    # check line_items each product if there is one that responds true to purchasable?
    line_items.any?(&:purchasable?)
  end

  def learning_items_titles
    line_items.map do |line_item|
      line_item.product&.learning_item&.lms_name || line_item.product&.title
    end
  end

  def valid_email?(email)
    URI::MailTo::EMAIL_REGEXP.match?(email)
  end

  def deliver_access_or_seats
    ::DeliverAccessOrSeatsService.call(
      user:,
      account:,
      locale: account.default_language_code,
      products_learning_items: products_metadata,
      registration_request: self,
      rationale: 'registration_request_approved'
    )
  end

  def stripe_payment_link_mode
    payment_modes = line_items.map { |line_item| line_item.product.payment_mode }.uniq
    if payment_modes.size > 1
      raise InconsistentStripePaymentModeError, "Different stripe payment modes for products in registration request #{id}"
    end
  
    payment_modes.first
  end

  def products_metadata
    line_items.map do |line_item|
        {
          product_id: line_item.product.id,
          quantity: line_item.quantity,
          learning_item_global_id: line_item.product.learning_item.to_global_id.to_s
        }
    end
  end

  def build_stripe_line_items
    line_items.map do |line_item|
      if line_item.purchasable?
        raise MissingStripePriceId, "Line item #{line_item.id} is missing a stripe id for product id #{line_item.product_id}" if line_item.product.stripe_test_price_id.nil? 
        {
          price: line_item.product.stripe_test_price_id,
          quantity: line_item.quantity,
        }
      end
    end
  end

  def stripe_payment_link_id
    stripe_payment_link_data['id'] if stripe_payment_link_data
  end

  def stripe_payment_link_url
    stripe_payment_link_data['url'] if stripe_payment_link_data
  end
end
