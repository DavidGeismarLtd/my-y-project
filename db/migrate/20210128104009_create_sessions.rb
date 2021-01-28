class CreateSessions < ActiveRecord::Migration[6.0]
  def change
    create_table :sessions do |t|
      t.jsonb :lms_data, null: false, default: '{}'
      t.index :lms_data, using: :gin
      t.timestamps
    end
    add_reference :sessions, :program, index: true
    add_reference :registrations, :session, index: true
  end
end
