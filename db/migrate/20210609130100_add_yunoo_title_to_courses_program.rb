class AddYunooTitleToCoursesProgram < ActiveRecord::Migration[6.0]
  def change
    add_column :courses_programs, :yunoo_title, :string
    remove_column :courses, :yunoo_title
  end
end
