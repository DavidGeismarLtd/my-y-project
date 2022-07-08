class AddFullToSessions < ActiveRecord::Migration[6.1]
  def change
    add_column :sessions, :fully_booked, :boolean, default: true
    add_index :sessions, :fully_booked
  end
end
