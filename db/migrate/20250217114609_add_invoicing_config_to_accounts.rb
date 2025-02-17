class AddInvoicingConfigToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :stripe_invoice_data, :jsonb, default: {}
  end
end
