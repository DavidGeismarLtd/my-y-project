class AddDurationInMinutesToYunooCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :yunoo_courses, :duration_in_minutes, :integer
  end
end
