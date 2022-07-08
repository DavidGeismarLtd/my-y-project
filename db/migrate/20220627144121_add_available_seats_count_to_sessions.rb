class AddAvailableSeatsCountToSessions < ActiveRecord::Migration[6.1]
  def change
    add_column :sessions, :available_seats_count, :integer
  end
end
