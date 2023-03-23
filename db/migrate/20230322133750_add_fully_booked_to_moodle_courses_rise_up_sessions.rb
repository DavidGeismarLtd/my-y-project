class AddFullyBookedToMoodleCoursesRiseUpSessions < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :fully_booked, :boolean, default: false
    add_column :moodle_courses, :available_seats_count, :integer
    add_column :rise_up_sessions, :fully_booked, :boolean, default: false
    add_column :rise_up_sessions, :available_seats_count, :integer
  end
end
