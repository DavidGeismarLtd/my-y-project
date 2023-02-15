class CreateMoodleCourses < ActiveRecord::Migration[7.0]
  def change
    create_table :moodle_courses do |t|
      t.references :account, null: false, foreign_key: true
      t.string :yunoo_title
      t.jsonb :lms_data, null: false, default: '{}'
      t.index :lms_data, using: :gin
      t.timestamps
    end
  end
end
