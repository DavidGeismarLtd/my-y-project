class CreateCarts < ActiveRecord::Migration[6.1]
  def change
    create_table :carts do |t|
      t.references :account
      t.references :user
      t.timestamps
    end

    create_table :cart_items do |t|
      t.references :cart
      t.references :product
      t.integer :quantity, default: 1
    end
    add_reference :cart_items, :learning_item, polymorphic: true, index: true
  end
end
