class RemoveNotNullConstraintSessionPathSession < ActiveRecord::Migration[7.0]
  def change
    change_column_null :three_sixty_learning_sessions, :program_id, true
    change_column_null :three_sixty_learning_path_sessions, :path_id, true
  end
end
