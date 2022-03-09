class AddStripeIdToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :stripe_product_id, :string
    add_column :products, :stripe_price_id, :string
    # Product.for_sale.find_each do |product|
    #   product.save(validate: false)
    # end
  end
end
