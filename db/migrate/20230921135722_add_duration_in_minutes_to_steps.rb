class AddDurationInMinutesToSteps < ActiveRecord::Migration[7.0]
  def change
    add_column :three_sixty_learning_steps, :duration_in_minutes, :integer
    add_column :three_sixty_learning_steps, :lms_name, :string
    rename_column :three_sixty_learning_steps, :order, :position
    add_column :three_sixty_learning_courses, :lms_name, :string
    add_column :rise_up_modules, :position, :integer
  end
end
