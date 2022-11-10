class CreateLearningPathsSessions < ActiveRecord::Migration[6.1]
  def change
    create_table :path_sessions do |t|
      t.references :path, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data, null: false, default: '{}'
      t.datetime :start_date
      t.datetime :end_date
      t.index :lms_data, using: :gin
      t.index :lms_id, unique: true
      t.timestamps
    end
  end
end
