class AddStripeAccountKindToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :stripe_account_kind, :string, default: 'connected'
  end
end
