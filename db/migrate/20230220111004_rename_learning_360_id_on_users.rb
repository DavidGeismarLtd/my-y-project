class RenameLearning360IdOnUsers < ActiveRecord::Migration[7.0]
  def change
    rename_column :users, :learning_360_id, :lms_id
    rename_column :users, :learning_360_creation_status, :lms_creation_status
    add_index :users, [:lms_id, :account_id], unique: true
  end
end
