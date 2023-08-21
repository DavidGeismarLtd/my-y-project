class AddStripeCancelationEventToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :stripe_revocation_event, foreign_key: { to_table: :stripe_events }
  end
end
