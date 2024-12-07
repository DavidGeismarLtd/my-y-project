# == Schema Information
#
# Table name: quotes
#
#  id                                :bigint           not null, primary key
#  accepted_at                       :datetime
#  billable_kind                     :string           default("individual")
#  billable_type                     :string           not null
#  canceled_at                       :datetime
#  city                              :string
#  currency                          :string
#  expires_at                        :datetime
#  from_city                         :string
#  from_company_name                 :string
#  from_company_number               :string
#  from_country                      :string
#  from_email                        :string
#  from_line_1                       :string
#  from_line_2                       :string
#  from_postal_code                  :string
#  from_tax_number                   :string
#  number                            :string
#  phone_number                      :string
#  purchase_order_number             :string
#  status                            :string           default("draft")
#  stripe_data                       :jsonb
#  subtotal_cents                    :integer
#  to_city                           :string
#  to_company_name                   :string
#  to_company_number                 :string
#  to_contact_email                  :string
#  to_contact_first_name             :string
#  to_contact_last_name              :string
#  to_contact_phone                  :string
#  to_country                        :string
#  to_email                          :string
#  to_first_name                     :string
#  to_full_name                      :string
#  to_last_name                      :string
#  to_line_1                         :string
#  to_line_2                         :string
#  to_phone                          :string           not null
#  to_postal_code                    :string
#  to_tax_number                     :string
#  total_cents                       :integer
#  total_discount_cents              :integer
#  total_tax_cents                   :integer
#  total_with_tax_and_discount_cents :integer          default(0), not null
#  total_with_tax_cents              :integer
#  total_without_tax_cents           :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  account_id                        :bigint           not null
#  billable_id                       :bigint           not null
#  stripe_quote_id                   :string
#  user_id                           :bigint           not null
#
# Indexes
#
#  index_quotes_on_account_id  (account_id)
#  index_quotes_on_billable    (billable_type,billable_id)
#  index_quotes_on_user_id     (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (user_id => users.id)
#
class Quote < ApplicationRecord
  include Tenantable
  include LineItemableSupport
  include BillableItemSupport
  has_one :invoice, dependent: :destroy, as: :originator
  has_many :subscriptions, dependent: :destroy
  enum status: { draft: 'draft', open: 'open', accepted: 'accepted', canceled: 'canceled' }, _prefix: true

  present_select_options(:status, :billable_kinds)

  def customer_full_name
    "#{to_first_name} #{to_last_name}"
  end

  def create_invoice_from_quote
    Invoice.transaction do
      invoice = Invoice.create!(
        billable_kind:,
        billable_type:,
        billable_id:,
        currency:,
        from_city:,
        from_company_name:,
        from_company_number:,
        from_country:,
        from_email:,
        from_line_1:,
        from_line_2:,
        from_postal_code:,
        from_tax_number:,
        number:,
        to_city:,
        to_company_name:,
        to_company_number:,
        to_contact_email:,
        to_contact_first_name:,
        to_contact_last_name:,
        to_contact_phone:,
        to_country:,
        to_email:,
        to_first_name:,
        to_last_name:,
        to_line_1:,
        to_line_2:,
        to_phone:,
        to_postal_code:,
        to_tax_number:,
        total_discount_cents:,
        total_tax_cents:,
        total_with_tax_and_discount_cents:,
        total_with_tax_cents:,
        total_without_tax_cents:,
        account_id:,
        user_id:,
        purchase_order_number:,
        originator: self
      )

      # Copy line items
      line_items.each do |line_item|
        LineItem.create!(
          line_itemable: invoice,
          currency: line_item.currency,
          description: line_item.description,
          quantity: line_item.quantity,
          total_without_tax_cents: line_item.total_without_tax_cents,
          vat_rate: line_item.vat_rate,
          account_id: line_item.account_id,
          product_id: line_item.product_id
        )
      end
      invoice
    end
  rescue StandardError => e
    # Handle any exceptions and roll back the transaction if necessary
    Rails.logger.error("Failed to create invoice from quote: #{e.message}")
    raise ActiveRecord::Rollback
  end
end
