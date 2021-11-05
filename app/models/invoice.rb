class Invoice < ApplicationRecord
  has_one_attached :pdf_record
  has_many :invoice_items, dependent: :destroy
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :user
  belongs_to :payment_transaction
  monetize :amount_subtotal_cents, :amount_total_cents, :amount_tax_cents
end
