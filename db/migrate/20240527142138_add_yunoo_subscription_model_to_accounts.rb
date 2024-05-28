class AddYunooSubscriptionModelToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :yunoo_subscription_model, :string, default: 'tokens'
    # Account.update_all(yunoo_subscription_model: 'tokens')

    # Account.find_by_subdomain("ecocert").update!(yunoo_subscription_model: "subscription")
  end
end
