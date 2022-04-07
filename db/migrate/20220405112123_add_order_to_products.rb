class AddOrderToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :order, :integer
    Program.find_each do |program|
      product = Product.find_by(
        learning_item_type: 'Product',
        learning_item_id: program.id,
        deprecated: false
      )
      if product && program.order
        product.update(order: program.order)
      end
    end
  end
end
