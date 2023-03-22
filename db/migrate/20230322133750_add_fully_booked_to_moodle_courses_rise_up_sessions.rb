class AddFullyBookedToMoodleCoursesRiseUpSessions < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :fully_booked, :boolean, default: false
    add_column :rise_up_sessions, :fully_booked, :boolean, default: false
  end
end
