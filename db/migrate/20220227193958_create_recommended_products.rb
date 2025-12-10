class CreateRecommendedProducts < ActiveRecord::Migration[6.1]
  def change
    create_table :recommendable_products_recommended_products do |t|
      t.integer :recommendable_product_id, null: false, foreign_key: true
      t.integer :recommended_product_id, null: false, foreign_key: true
      t.timestamps
    end
    add_index :recommendable_products_recommended_products, [:recommendable_product_id, :recommended_product_id], unique: true, name: 'recommendable_recommended_products'
  end
end
