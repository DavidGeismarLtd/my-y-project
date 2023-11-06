class AddStripeDataToUsersAndOrganizations < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :stripe_data, :jsonb, default: {}
    add_column :organizations, :stripe_data, :jsonb, default: {}
    add_column :organizations, :stripe_customer_id, :string
  end
end
