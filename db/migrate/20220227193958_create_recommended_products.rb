class CreateRecommendedProducts < ActiveRecord::Migration[6.1]
  def change
    create_table :recommendable_products_recommended_products do |t|
      t.integer :recommendable_product_id, null: false, foreign_key: true
      t.integer :recommended_product_id, null: false, foreign_key: true
      t.timestamps
    end
    add_index :recommendable_products_recommended_products, [:recommendable_product_id, :recommended_product_id], unique: true, name: 'recommendable_recommended_products'
    ActiveRecord::Base.connection.execute('select * from recommendable_programs_recommended_programs').each do |recommendable_programs_recommended_programs|
      recommendable_program = Program.find_by(id: recommendable_programs_recommended_programs['recommendable_program_id'])
      recommended_program = Program.find_by(id: recommendable_programs_recommended_programs['recommended_program_id'])

      recommendable_product = recommendable_program&.active_product
      recommended_product = recommended_program&.active_product

      if recommendable_product && recommended_product
        RecommendableProductsRecommendedProduct.create(
          recommendable_product_id: recommendable_product.id,
          recommended_product_id: recommended_product.id
        )
      end
    end
  end
end
