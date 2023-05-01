class AddSubscriptionIdToStripeEvents < ActiveRecord::Migration[7.0]
  def change
    add_reference :stripe_events, :subscription, optional: true, foreign_key: true
  end
end
