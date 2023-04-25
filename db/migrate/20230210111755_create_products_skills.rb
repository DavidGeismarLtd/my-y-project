class CreateProductsSkills < ActiveRecord::Migration[7.0]
  def change
    create_table :products_skills do |t|
      t.references :skill, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
    end

    # LearningItemsSkill.find_each do |learning_item_skill|
    #   if learning_item_skill.visible
    #     skill = learning_item_skill.skill
    #     learning_item_skill.learning_item.products.find_each do |product|
    #       ProductsSkill.create(product:, skill:)
    #     end
    #   end
    # end
  end
end
