class InvoiceItem < ApplicationRecord
  belongs_to :invoice
  monetize :amount_subtotal_cents
end
