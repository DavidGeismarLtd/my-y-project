  class FixNilPathIdInPathSessions < ActiveRecord::Migration[7.0]
    def up
      # Adding NOT NULL constraint to path_id
      change_column_null :three_sixty_learning_path_sessions, :path_id, false
    end

    def down
      # Remove the not null constraint to allow null values again
      change_column_null :three_sixty_learning_path_sessions, :path_id, true
    end
  end
