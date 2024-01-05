class RemoveUnusedColumnsPathsCourse < ActiveRecord::Migration[7.0]
  def change
    remove_column :yunoo_paths, :description, :text
    remove_column :yunoo_paths, :name, :string
    remove_column :yunoo_courses, :description, :text
    remove_column :yunoo_courses, :name, :string
    remove_column :yunoo_paths_steps, :description, :text
    remove_column :yunoo_paths_steps, :name, :string
  end
end
