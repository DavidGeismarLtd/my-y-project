class Invoice < ApplicationRecord
  has_many :invoice_items, dependent: :destroy
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :user
  belongs_to :payment_transaction
  monetize :amount_subtotal_cents, :amount_total_cents, :amount_tax_cents

  STATUS_CLASS = {
    draft: 'badge badge-secondary',
    sent: 'badge badge-primary',
    paid: 'badge badge-success'
  }.freeze

  def subtotal
    invoice_items.map { |item| item.qty * item.price }.sum
  end

  def discount_calculated
    subtotal * (discount / 100.0)
  end

  def vat_calculated
    (subtotal - discount_calculated) * (vat / 100.0)
  end

  def total
    subtotal - discount_calculated + vat_calculated
  end

  def status_class
    STATUS_CLASS[status.to_sym]
  end
end
