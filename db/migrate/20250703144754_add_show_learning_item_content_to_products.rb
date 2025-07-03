class AddShowLearningItemContentToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :show_learning_item_content, :boolean, default: true, null: false
  end
end
