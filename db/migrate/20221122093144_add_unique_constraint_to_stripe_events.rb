class AddUniqueConstraintToStripeEvents < ActiveRecord::Migration[6.1]
  def change
    add_index :stripe_events, :stripe_event_id, unique: true
  end
end
