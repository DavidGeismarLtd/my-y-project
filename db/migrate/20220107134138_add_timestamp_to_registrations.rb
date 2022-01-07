class AddTimestampToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_column :registrations, :created_at, :timestamp
    add_column :registrations, :updated_at, :timestamp
  end
end
