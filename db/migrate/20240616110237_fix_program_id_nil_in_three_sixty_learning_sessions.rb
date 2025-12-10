class FixProgramIdNilInThreeSixtyLearningSessions < ActiveRecord::Migration[7.0]
  def up
    # Adding NOT NULL constraint to program_id
    change_column_null :three_sixty_learning_sessions, :program_id, false
  end

  def down
    # Remove the not null constraint to allow null values again
    change_column_null :three_sixty_learning_sessions, :program_id, true
  end
end
