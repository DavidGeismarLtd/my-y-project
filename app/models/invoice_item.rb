# == Schema Information
#
# Table name: invoice_items
#
#  id                    :bigint           not null, primary key
#  amount_subtotal_cents :integer
#  currency              :string
#  description           :string
#  quantity              :integer
#  vat_rate              :decimal(, )
#  created_at            :datetime         not null
#  updated_at            :datetime         not null
#  invoice_id            :bigint           not null
#
# Indexes
#
#  index_invoice_items_on_invoice_id  (invoice_id)
#
# Foreign Keys
#
#  fk_rails_...  (invoice_id => invoices.id)
#
class InvoiceItem < ApplicationRecord
  belongs_to :invoice
  monetize :amount_subtotal_cents
end
