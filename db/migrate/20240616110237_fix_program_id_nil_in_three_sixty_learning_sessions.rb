class FixProgramIdNilInThreeSixtyLearningSessions < ActiveRecord::Migration[7.0]
  def up
    # Fixing nil program_id based on lms_data and account_id
    ThreeSixtyLearning::Session.where(program_id: nil).find_each do |program_session|
      program = ThreeSixtyLearning::Program.find_by(lms_id: program_session.lms_data['programTemplate'], account_id: program_session.account_id)
      if program
        program_session.update!(program_id: program.id)
      else
        # Optionally handle the case where no program is found
        # For example, delete the session, log a warning, or assign a default program
        Rails.logger.warn("No corresponding program found for session #{program_session.id}")
        program_session.destroy # Uncomment if you decide to delete these records
        # program_session.destroy # Uncomment if you decide to delete these records
        # Or assign a default program:
        # default_program = ThreeSixtyLearning::program.find_by(default_condition_here)
        # program_session.update!(program_id: default_program.id) if default_program
      end
    end

    # Adding NOT NULL constraint to program_id
    change_column_null :three_sixty_learning_sessions, :program_id, false

    # Adding the foreign key constraint
    # add_foreign_key :three_sixty_learning_sessions, :three_sixty_learning_programs, column: :program_id
  end

  def down
    # If rolling back the migration, remove the foreign key first
    # remove_foreign_key :three_sixty_learning_sessions, column: :program_id

    # Remove the not null constraint to allow null values again
    change_column_null :three_sixty_learning_sessions, :program_id, true
  end
end
