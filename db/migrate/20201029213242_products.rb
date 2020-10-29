class Products < ActiveRecord::Migration[6.0]
  def change
    create_table :products do |t|
      t.string :item_type
      t.integer :item_id
      t.integer :price_in_cents
      t.timestamps
    end
  end
end
