class CreateRiseUpSessions < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_sessions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :rise_up_training, null: false, foreign_key: true
      t.jsonb :lms_data, null: false, default: '{}'
      t.string :lms_id, null: false
      t.datetime :start_date
      t.datetime :end_date
      t.index :lms_data, using: :gin
      t.index [:lms_id, :account_id], unique: true
      t.timestamps
    end
  end
end
