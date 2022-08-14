class AddUniqueIndexLmsResources < ActiveRecord::Migration[6.1]
  def change
    remove_index :programs, [:lms_id, :account_id]
    remove_index :sessions, [:lms_id, :account_id]
    remove_index :groups, [:lms_id, :account_id]
    remove_index :skills, [:lms_id, :account_id]
    remove_index :courses, [:lms_id, :account_id]

    add_index :programs, [:lms_id, :account_id], unique: true
    add_index :sessions, [:lms_id, :account_id], unique: true
    add_index :groups, [:lms_id, :account_id], unique: true
    add_index :skills, [:lms_id, :account_id], unique: true
    add_index :courses, [:lms_id, :account_id], unique: true
  end
end
