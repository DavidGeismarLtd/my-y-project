class Invoice < ApplicationRecord
  has_one_attached :pdf_record
  has_many :invoice_items, dependent: :destroy
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :user
  belongs_to :payment_transaction
  monetize :amount_subtotal_cents, :amount_total_cents, :amount_tax_cents

  def to_address
    "#{to_line_1} #{to_line_2} #{to_postal_code} #{to_city}"
  end

  def to_line_1_2
    "#{to_line_1} #{to_line_2}"
  end

  def from_address
    "#{from_line_1} #{from_line_2} #{from_postal_code} #{from_city}"
  end
end
