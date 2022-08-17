class RemoveLearningItemFromorganizationCredit < ActiveRecord::Migration[6.1]
  def change
    remove_column :organization_credits, :learning_item_type
    remove_column :organization_credits, :learning_item_id
  end
end
