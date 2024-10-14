class AddPaystackPlansToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :paystack_test_plan_id, :string
    add_column :products, :paystack_live_plan_id, :string
  end
end
