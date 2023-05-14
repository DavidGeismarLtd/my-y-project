class RemoveUniqueIndexFromRegistrations < ActiveRecord::Migration[7.0]
  def change
    remove_index :registrations, name: 'index_registrations_on_user_and_learning_item'
    add_index :registrations, [:user_id, :learning_item_type, :learning_item_id], name: 'index_registrations_on_user_and_learning_item'  
  end
end
