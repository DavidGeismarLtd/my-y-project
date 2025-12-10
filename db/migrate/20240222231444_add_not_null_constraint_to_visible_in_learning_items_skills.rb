class AddNotNullConstraintToVisibleInLearningItemsSkills < ActiveRecord::Migration[7.0]
  def up
    # Change the column to not allow NULL values and set a default
    change_column_null :learning_items_skills, :visible, false
    change_column_default :learning_items_skills, :visible, true
  end

  def down
    # Optional: Revert the NOT NULL constraint in the down method
    change_column_null :learning_items_skills, :visible, true
    change_column_default :learning_items_skills, :visible, nil
  end
end
