class AddAccountToCoursesProgram < ActiveRecord::Migration[6.0]
  def change
    add_reference :courses_programs, :account, index: true
    # CoursesProgram.find_each do |course_program|
    #   course_program.account = course_program.program.account
    #   course_program.save
    # end
  end
end
