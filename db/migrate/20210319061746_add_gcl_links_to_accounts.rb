class AddGclLinksToAccounts < ActiveRecord::Migration[6.0]
  def change
    add_column :plan_subscriptions, :gcl_links, :jsonb, default: {}
  end
end
