class AddUniqueIndexToEntitiesProducts < ActiveRecord::Migration[7.0]
  def change
    add_index :entities_products, [:entity_id, :product_id], unique: true
  end
end
