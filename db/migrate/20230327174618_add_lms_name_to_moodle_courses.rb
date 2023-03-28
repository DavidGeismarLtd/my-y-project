class AddLmsNameToMoodleCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :lms_name, :string
  end
end
