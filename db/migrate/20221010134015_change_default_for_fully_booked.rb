class ChangeDefaultForFullyBooked < ActiveRecord::Migration[6.1]
  def change
    change_column_default :sessions, :fully_booked, false 
  end
end
