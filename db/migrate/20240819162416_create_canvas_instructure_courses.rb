class CreateCanvasInstructureCourses < ActiveRecord::Migration[7.0]
  def change
    create_table :canvas_instructure_courses do |t|
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.string :lifecycle, default: 'live'
      t.references :account, null: false, foreign_key: true

      t.timestamps
    end

    add_index :canvas_instructure_courses, [:lms_id, :account_id], unique: true
  end
end
