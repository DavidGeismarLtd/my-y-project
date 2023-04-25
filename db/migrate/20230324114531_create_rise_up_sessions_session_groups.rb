class CreateRiseUpSessionsSessionGroups < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_session_groups do |t|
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
    create_table :rise_up_sessions_session_groups do |t|
      t.belongs_to :rise_up_session_group, index: { name: 'index_rise_up_sessions_session_groups_on_session_group_id' }
      t.belongs_to :rise_up_session
      t.index [:rise_up_session_group_id, :rise_up_session_id], unique: true, name: 'index_ru_sessions_sess_groups_on_sess_group_id_and_sess_id'
    end
  end
end
