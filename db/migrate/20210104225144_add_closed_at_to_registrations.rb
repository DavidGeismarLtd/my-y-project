class AddClosedAtToRegistrations < ActiveRecord::Migration[6.0]
  def change
    add_column :registrations, :closed_at, :datetime
  end
end
