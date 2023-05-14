class AddSubscriptionIdToRegistrations < ActiveRecord::Migration[7.0]
  def change
    add_reference :registrations, :subscription, optional: true, foreign_key: true
  end
end
