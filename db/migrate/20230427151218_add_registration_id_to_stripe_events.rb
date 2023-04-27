class AddRegistrationIdToStripeEvents < ActiveRecord::Migration[7.0]
  def change
    remove_foreign_key :registrations, :stripe_events, column: :stripe_revokation_event_id
    add_reference :registrations, :stripe_events, optional: true, foreign_key: true
  end
end
