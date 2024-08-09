class AddPaymentDetailsToGlobalConfig < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :iban, :string
    add_column :global_configs, :bic, :string
    add_column :global_configs, :bank_account_name, :string
  end
end
