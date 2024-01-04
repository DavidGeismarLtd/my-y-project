class AddIdentifierToYunooPathAndCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :yunoo_paths, :identifier, :string
    add_column :yunoo_courses, :identifier, :string
  end
end
