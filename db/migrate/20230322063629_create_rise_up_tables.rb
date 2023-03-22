class CreateRiseUpTables < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_trainings do |t|
      t.references :account, null: false, foreign_key: true
      t.string :yunoo_title
      t.jsonb :lms_data, null: false, default: '{}'
      t.string :lms_id, null: false
      t.string :lms_name
      t.index [:lms_id, :account_id], unique: true
      t.index :lms_data, using: :gin
      t.timestamps
    end

    create_table :rise_up_training_paths do |t|
      t.references :account, null: false, foreign_key: true
      t.string :yunoo_title
      t.string :lms_name
      t.jsonb :lms_data, null: false, default: '{}'
      t.string :lms_id, null: false
      t.index [:lms_id, :account_id], unique: true
      t.index :lms_data, using: :gin
      t.timestamps
    end
  end
end
