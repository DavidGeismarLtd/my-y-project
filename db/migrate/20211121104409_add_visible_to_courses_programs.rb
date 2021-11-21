class AddVisibleToCoursesPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :courses_programs, :visible, :boolean, default: true
  end
end
