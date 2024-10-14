class AddPaystackDataToInvoices < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :paystack_data, :jsonb
  end
end
