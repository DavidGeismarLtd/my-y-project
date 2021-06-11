class AddPositionToCoursesProgram < ActiveRecord::Migration[6.0]
  def change
    add_column :courses_programs, :position, :integer
  end
end
