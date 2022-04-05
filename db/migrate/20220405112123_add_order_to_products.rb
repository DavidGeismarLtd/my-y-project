class AddOrderToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :order, :integer
    Program.find_each do |program|
      product = program.active_product
      if product && program.order
        product.update(order: program.order)
      end
    end
  end
end
