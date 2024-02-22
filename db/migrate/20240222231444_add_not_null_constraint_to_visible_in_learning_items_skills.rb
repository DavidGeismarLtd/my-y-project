class AddNotNullConstraintToVisibleInLearningItemsSkills < ActiveRecord::Migration[7.0]
  def up
    # If there are existing records with `visible` as NULL, set them to a default value first
    # Choose `true` or `false` as per your application's requirements
    LearningItemsSkill.where(visible: nil).update_all(visible: true)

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
