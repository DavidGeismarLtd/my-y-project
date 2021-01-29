class DropSessions < ActiveRecord::Migration[6.0]

  def change
    remove_column :registrations, :session_id
    drop_table :sessions
  end
end
