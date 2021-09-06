class AddStripeModesToAccounts < ActiveRecord::Migration[6.0]
  def change
    rename_column :accounts, :stripe_mode, :stripe_payment_mode
    add_column :accounts, :stripe_account_mode, :string, default: 'live'
  end
end
