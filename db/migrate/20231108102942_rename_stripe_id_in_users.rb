class RenameStripeIdInUsers < ActiveRecord::Migration[7.0]
  def change
    rename_column :users, :stripe_live_id, :stripe_live_customer_id
    rename_column :users, :stripe_test_id, :stripe_test_customer_id
    rename_column :organizations, :stripe_customer_id, :stripe_live_customer_id
    add_column :organizations, :stripe_test_customer_id, :string
  end
end
