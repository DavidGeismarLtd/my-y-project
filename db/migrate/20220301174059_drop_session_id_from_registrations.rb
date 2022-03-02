class DropSessionIdFromRegistrations < ActiveRecord::Migration[6.1]
  def change
    remove_column :registrations, :session_id
  end
end
