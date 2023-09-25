class CreateMoodleModules < ActiveRecord::Migration[7.0]
  def change
    create_table :moodle_modules do |t|
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.references :account, null: false, foreign_key: true
      t.integer :duration_in_minutes, default: 0
      t.integer :position
      t.references :section, null: false, foreign_key: { to_table: :moodle_sections }

      t.timestamps
    end

    add_index :moodle_modules, [:lms_id, :account_id], unique: true
  end
end
