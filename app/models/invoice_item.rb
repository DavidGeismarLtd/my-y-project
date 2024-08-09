# == Schema Information
#
# Table name: invoice_items
#
#  id                      :bigint           not null, primary key
#  currency                :string
#  description             :string
#  quantity                :integer
#  total_without_tax_cents :integer
#  vat_rate                :decimal(, )
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  invoice_id              :bigint           not null
#  product_id              :bigint
#
# Indexes
#
#  index_invoice_items_on_invoice_id  (invoice_id)
#  index_invoice_items_on_product_id  (product_id)
#
# Foreign Keys
#
#  fk_rails_...  (invoice_id => invoices.id)
#  fk_rails_...  (product_id => products.id)
#
class InvoiceItem < ApplicationRecord
  belongs_to :invoice
  belongs_to :product
  monetize :total_without_tax_cents

  def compute_total!
    self.total_without_tax_cents = product.default_price_without_tax_cents * quantity
  end
end
