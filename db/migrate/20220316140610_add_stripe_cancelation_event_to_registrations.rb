class AddStripeCancelationEventToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_column :registrations, :stripe_cancellation_event, :jsonb, default: '{}'
  end
end
