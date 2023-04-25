class AddLmsIdToMoodleCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :lms_id, :string
    add_index(:moodle_courses, %i[lms_id account_id])
  end
end
