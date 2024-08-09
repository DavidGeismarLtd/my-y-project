  class FixNilPathIdInPathSessions < ActiveRecord::Migration[7.0]
    def up
      # Fixing nil path_id based on lms_data and account_id
      ThreeSixtyLearning::PathSession.where(path_id: nil).find_each do |path_session|
        path = ThreeSixtyLearning::Path.find_by(lms_id: path_session.lms_data['pathId'], account_id: path_session.account_id)
        if path
          path_session.update!(path_id: path.id)
        else
          # Optionally handle the case where no path is found
          # For example, delete the session, log a warning, or assign a default path
          Rails.logger.warn("No corresponding path found for session #{path_session.id}")
          # path_session.destroy # Uncomment if you decide to delete these records
          # Or assign a default path:
          # default_path = ThreeSixtyLearning::Path.find_by(default_condition_here)
          # path_session.update!(path_id: default_path.id) if default_path
        end
      end

        # Adding NOT NULL constraint to path_id
        change_column_null :three_sixty_learning_path_sessions, :path_id, false

        # Adding the foreign key constraint
        # add_foreign_key :three_sixty_learning_path_sessions, :three_sixty_learning_paths, column: :path_id
    end

    def down
      # If rolling back the migration, remove the foreign key first
      # remove_foreign_key :three_sixty_learning_path_sessions, column: :path_id

      # Remove the not null constraint to allow null values again
      change_column_null :three_sixty_learning_path_sessions, :path_id, true
    end
  end
