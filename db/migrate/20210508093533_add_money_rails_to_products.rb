class AddMoneyRailsToProducts < ActiveRecord::Migration[6.0]
  def change
    change_table :products do |t|
      t.monetize :price # Rails 4x and above
    end
    # Product.find_each do |product|
    #   product.price_cents = product.price_in_cents
    #   product.save(validate: false)
    # end
    remove_column :products, :price_in_cents
  end
end
