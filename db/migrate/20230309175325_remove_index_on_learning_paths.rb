class RemoveIndexOnLearningPaths < ActiveRecord::Migration[7.0]
  def change
    remove_index :three_sixty_learning_paths, :lms_id
    add_index :three_sixty_learning_paths, [:lms_id, :account_id], unique: true
    remove_index :three_sixty_learning_path_sessions, :lms_id
    add_index :three_sixty_learning_path_sessions, [:lms_id, :account_id], unique: true, name: "index_360_path_sessions_on_lms_id_account_id"
  end
end
