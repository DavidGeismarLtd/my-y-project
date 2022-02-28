class RenameItemToLearningItems < ActiveRecord::Migration[6.1]
  def change
    rename_column :products, :item_type, :learning_item_type
    rename_column :products, :item_id, :learning_item_id
  end
end
