class AddStartDateEndDateToMoodleCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :start_date, :datetime
    add_column :moodle_courses, :end_date, :datetime
    Moodle::Course.find_each do |course|
      course.start_date = course.startdate
      course.end_date = course.enddate
      course.save
    end
  end
end
