class FixVisibleNullConstraintInCoursesProgram < ActiveRecord::Migration[7.0]
  def change
    change_column_null :three_sixty_learning_courses_programs, :visible, false, true
    change_column_default :three_sixty_learning_courses_programs, :visible, true
  end
end
