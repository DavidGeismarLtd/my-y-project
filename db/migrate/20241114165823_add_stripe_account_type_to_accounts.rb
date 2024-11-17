class AddStripeAccountTypeToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :stripe_account_type, :string, default: 'connected'
  end
end
