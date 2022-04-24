class AddStripeProductFields < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :stripe_product_name, :string
    add_column :products, :stripe_product_description, :string
    remove_column :products, :stripe_pricing
  end
end
