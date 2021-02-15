class DropAllUnnecessaryFieldsAndTables < ActiveRecord::Migration[6.0]
  def change
    remove_column :registrations, :user_id
  end
end
