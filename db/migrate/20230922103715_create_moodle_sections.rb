class CreateMoodleSections < ActiveRecord::Migration[7.0]
  def change
    create_table :moodle_sections do |t|
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.references :account, null: false, foreign_key: true
      t.integer :position
      t.references :course, null: false, foreign_key: { to_table: :moodle_courses }

      t.timestamps
    end

    add_index :moodle_sections, [:lms_id, :account_id], unique: true
  end
end
