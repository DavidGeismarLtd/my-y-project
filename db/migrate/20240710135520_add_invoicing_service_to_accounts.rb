class AddInvoicingServiceToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :invoicing_service, :string, default: 'stripe'
    remove_column :global_configs, :stripe_invoicing
  end
end
