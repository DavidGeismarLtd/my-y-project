class AddSubscriptionActiveToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :subscription_active, :boolean, default: false
    add_column :accounts, :blocked, :boolean, default: false
  end
end
