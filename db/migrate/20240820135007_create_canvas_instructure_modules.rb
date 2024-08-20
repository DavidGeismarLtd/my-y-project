class CreateCanvasInstructureModules < ActiveRecord::Migration[7.0]
  def change
    create_table :canvas_instructure_modules do |t|
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.references :account, null: false, foreign_key: true
      t.integer :duration_in_minutes, default: 0
      t.integer :position
      t.string :slug
      t.index %i[slug account_id], unique: true
      t.references :course, null: false, foreign_key: { to_table: :canvas_instructure_courses }
      
      t.timestamps
    end

    add_index :canvas_instructure_modules, [:lms_id, :account_id], unique: true
  end
end
