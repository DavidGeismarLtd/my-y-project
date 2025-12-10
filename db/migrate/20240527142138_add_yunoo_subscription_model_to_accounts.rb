class AddYunooSubscriptionModelToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :yunoo_subscription_model, :string, default: 'tokens'
  end
end
