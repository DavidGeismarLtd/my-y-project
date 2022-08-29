class AddTestObjectsIds < ActiveRecord::Migration[6.1]
  def change
    rename_column :products, :stripe_product_id, :stripe_live_product_id
    add_column :products, :stripe_test_product_id, :string
    rename_column :products, :stripe_price_id, :stripe_live_price_id
    add_column :products, :stripe_test_price_id, :string
    rename_column :users, :stripe_id, :stripe_live_id
    add_column :users, :stripe_test_id, :string
  end
end
