class CreateLearningPaths < ActiveRecord::Migration[6.1]
  def change
    create_table :paths do |t|
      t.references :account, null: false, foreign_key: true
      t.string :lms_name
      t.string :lms_id
      t.jsonb :lms_data, null: false, default: '{}'
      t.index :lms_data, using: :gin
      t.index :lms_id, unique: true
      t.timestamps
    end
  end
end
