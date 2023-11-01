class AddStripeDataToInvoices < ActiveRecord::Migration[7.0]
  def change
    # add jsonb column
    add_column :invoices, :stripe_data, :jsonb, default: {}
    # add_ref to quote
    add_reference :invoices, :quote, foreign_key: true
    add_column :invoices, :stripe_invoice_id, :string
  end
end
