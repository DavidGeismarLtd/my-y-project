class CreateLearningPaths < ActiveRecord::Migration[6.1]
  def change
    create_table :learning_paths do |t|
      t.jsonb :lms_data, null: false, default: '{}'
      t.index :lms_data, using: :gin
      t.timestamps
    end
  end
end
