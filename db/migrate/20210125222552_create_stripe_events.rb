class CreateStripeEvents < ActiveRecord::Migration[6.0]
  def change
    create_table :stripe_events do |t|
      t.string :stripe_event_id
      t.datetime :processed_at

      t.timestamps
    end
  end
end
