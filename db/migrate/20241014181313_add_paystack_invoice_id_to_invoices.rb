class AddPaystackInvoiceIdToInvoices < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :paystack_invoice_id, :string
  end
end
