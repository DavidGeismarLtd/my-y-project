class AddSeatsToRiseUpSessionGroups < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_session_groups, :available_seats_count, :integer
    add_column :rise_up_session_groups, :fully_booked, :boolean, default: false

  end
end
