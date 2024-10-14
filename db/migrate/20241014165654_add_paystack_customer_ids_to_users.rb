class AddPaystackCustomerIdsToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :paystack_live_customer_id, :string
    add_column :users, :paystack_test_customer_id, :string
    # organizations
    add_column :organizations, :paystack_live_customer_id, :string
    add_column :organizations, :paystack_test_customer_id, :string
  end
end
