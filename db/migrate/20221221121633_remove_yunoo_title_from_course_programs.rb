class RemoveYunooTitleFromCoursePrograms < ActiveRecord::Migration[6.1]
  def change
    remove_column :courses_programs, :yunoo_title, :string
  end
end
