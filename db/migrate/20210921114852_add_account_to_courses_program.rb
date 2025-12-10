class AddAccountToCoursesProgram < ActiveRecord::Migration[6.0]
  def change
    add_reference :courses_programs, :account, index: true
  end
end
