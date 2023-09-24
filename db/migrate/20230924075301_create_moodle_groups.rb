class CreateMoodleGroups < ActiveRecord::Migration[7.0]
  def change
    create_table :moodle_groups do |t|
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.references :account, null: false, foreign_key: true

      t.timestamps
    end

    add_index :moodle_groups, [:lms_id, :account_id], unique: true
  end
end
