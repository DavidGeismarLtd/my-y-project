class AddStartDateEndDateToMoodleCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :start_date, :datetime
    add_column :moodle_courses, :end_date, :datetime
  end
end
