class AddInvoicingServiceToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :invoicing_service, :string, default: 'stripe'

    Account.find_each do |account|
      next unless account.global_config
      account.invoicing_service = account.global_config.stripe_invoicing ? 'stripe' : 'yunoo'
      account.save
    end

    remove_column :global_configs, :stripe_invoicing
  end
end
