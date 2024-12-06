# == Schema Information
#
# Table name: invoices
#
#  id                                   :bigint           not null, primary key
#  billable_kind                        :string           default("individual")
#  billable_type                        :string           not null
#  currency                             :string
#  from_city                            :string
#  from_company_name                    :string
#  from_company_number                  :string
#  from_country                         :string
#  from_email                           :string
#  from_line_1                          :string
#  from_line_2                          :string
#  from_postal_code                     :string
#  from_tax_number                      :string
#  number                               :string
#  originator_type                      :string
#  paystack_data                        :jsonb
#  purchase_order_number                :string
#  status                               :string           default("draft")
#  stripe_data                          :jsonb
#  to_city                              :string
#  to_company_name                      :string
#  to_company_number                    :string
#  to_contact_email                     :string
#  to_contact_first_name                :string
#  to_contact_last_name                 :string
#  to_contact_phone                     :string
#  to_country                           :string
#  to_email                             :string
#  to_first_name                        :string
#  to_full_name                         :string
#  to_last_name                         :string
#  to_line_1                            :string
#  to_line_2                            :string
#  to_phone                             :string
#  to_postal_code                       :string
#  to_tax_number                        :string
#  total_discount_cents                 :integer
#  total_tax_cents                      :integer
#  total_with_tax_and_discount_cents    :integer          default(0), not null
#  total_with_tax_and_discount_currency :string           default("USD"), not null
#  total_with_tax_cents                 :integer
#  total_without_tax_cents              :integer
#  created_at                           :datetime         not null
#  updated_at                           :datetime         not null
#  account_id                           :bigint           not null
#  billable_id                          :bigint           not null
#  originator_id                        :bigint
#  payment_transaction_id               :bigint
#  paystack_invoice_id                  :string
#  quote_id                             :bigint
#  stripe_invoice_id                    :string
#  subscription_id                      :bigint
#  user_id                              :bigint           not null
#
# Indexes
#
#  index_invoices_on_account_id                         (account_id)
#  index_invoices_on_billable                           (billable_type,billable_id)
#  index_invoices_on_originator_id_and_originator_type  (originator_id,originator_type) UNIQUE WHERE ((originator_type)::text = ANY (ARRAY[('PaymentTransaction'::character varying)::text, ('Quote'::character varying)::text]))
#  index_invoices_on_originator_type_and_originator_id  (originator_type,originator_id)
#  index_invoices_on_payment_transaction_id             (payment_transaction_id) UNIQUE
#  index_invoices_on_quote_id                           (quote_id)
#  index_invoices_on_subscription_id                    (subscription_id)
#  index_invoices_on_user_id                            (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (payment_transaction_id => payment_transactions.id)
#  fk_rails_...  (subscription_id => subscriptions.id)
#  fk_rails_...  (user_id => users.id)
#
class Invoice < ApplicationRecord
  include Tenantable
  # time to move invoice_items to line_items
  include LineItemableSupport
  include BillableItemSupport

  # associations
  has_many :organization_credits, dependent: :nullify
  has_many :registrations, dependent: :nullify
  has_many :stripe_events, dependent: :destroy
  enum status: { draft: 'draft', open: 'open', sent: 'sent', paid: 'paid', cancelled: 'cancelled', pending: 'pending' },
       _prefix: true

  belongs_to :originator, polymorphic: true, optional: true
  has_one :self_ref, class_name: 'Invoice', foreign_key: :id
  # prefix all those association with the LMS
  # originator can be subscription quote or payment transaction
  has_one :subscription, through: :self_ref, source: :originator, source_type: Subscription.name,
                         class_name: Subscription.name
  has_one :quote, through: :self_ref, source: :originator,
                  source_type: Quote.name, class_name: Quote.name
  has_one :payment_transaction, through: :self_ref, source: :originator, source_type: PaymentTransaction.name,
                                class_name: PaymentTransaction.name

  # Validation to ensure presence
  validate :validate_unique_originator_for_transactions_and_quotes

  def addressable_name
    if billable_kind_company?
      to_company_name
    else
      "#{to_first_name} #{to_last_name}"
    end
  end

  def to_address
    "#{to_line_1} #{to_line_2} #{to_postal_code} #{to_city}"
  end

  def hosted_invoice_url
    if account.invoicing_service_stripe?
      if stripe_data.is_a?(Hash)
        stripe_data['hosted_invoice_url']
      else
        JSON.parse(stripe_data)['hosted_invoice_url']
      end
    elsif account.invoicing_service_paystack?
      "https://paystack.com/pay/#{paystack_data['request_code']}"
    end
  end

  def full_name
    "#{to_first_name} #{to_last_name}"
  end

  def to_line_1_2
    "#{to_line_1} #{to_line_2}"
  end

  def from_address
    "#{from_line_1} #{from_line_2} #{from_postal_code} #{from_city}"
  end

  # compute totals dont calculate the taxes at the moment
  # if we have stripe_tax active
  # we should call it to compute the tax details

  private

  def validate_unique_originator_for_transactions_and_quotes
    # Check only for PaymentTransaction or Quote types
    return unless %w[PaymentTransaction Quote].include?(originator_type)

    # Check if any other invoices exist with the same originator_id and originator_type
    matching_invoices = Invoice.where(originator_id:, originator_type:)
    return unless matching_invoices.exists? && (new_record? || matching_invoices.where.not(id:).exists?)

    errors.add(:originator_id, "has already been taken for a #{originator_type}")
  end
end
