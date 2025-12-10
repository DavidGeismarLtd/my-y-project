class CreateProductsSkills < ActiveRecord::Migration[7.0]
  def change
    create_table :products_skills do |t|
      t.references :skill, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
    end
  end
end
