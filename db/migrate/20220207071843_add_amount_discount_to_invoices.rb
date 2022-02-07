class AddAmountDiscountToInvoices < ActiveRecord::Migration[6.1]
  def change
    add_column :invoices, :amount_discount_cents, :integer
  end
end
