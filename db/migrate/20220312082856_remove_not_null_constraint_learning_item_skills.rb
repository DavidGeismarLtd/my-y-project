class RemoveNotNullConstraintLearningItemSkills < ActiveRecord::Migration[6.1]
  def change
    change_column_null :learning_items_skills, :program_id, true
  end
end
