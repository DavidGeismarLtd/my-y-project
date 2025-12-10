class OnlyKeepDurationInMinutes < ActiveRecord::Migration[7.0]
  def change
    remove_column :products, :duration_in_hours, :integer
    remove_column :three_sixty_learning_courses, :duration_in_hours, :integer
  end
end
