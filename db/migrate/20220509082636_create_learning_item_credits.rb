class CreateLearningItemCredits < ActiveRecord::Migration[6.1]
  def change
    create_table :business_managers_learning_items do |t|
      t.references :user
      t.references :learning_item, polymorphic: true, index: false
      t.integer :credit_count
    end
    add_index :business_managers_learning_items, [:user_id, :learning_item_type, :learning_item_id], unique: true, name: :index_business_manager_learning_item
  end
end
