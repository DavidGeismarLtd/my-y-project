class AddSlugToCanvasCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :canvas_instructure_courses, :slug, :string
    
    add_index :canvas_instructure_courses, [:slug, :account_id], unique: true, name: 'index_canvas_courses_on_slug_and_account_id'
  end
end
