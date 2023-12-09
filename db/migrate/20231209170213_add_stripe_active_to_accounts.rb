class AddStripeActiveToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :stripe_active, :boolean, default: false
    Account.update_all(stripe_active: true)
  end
end
