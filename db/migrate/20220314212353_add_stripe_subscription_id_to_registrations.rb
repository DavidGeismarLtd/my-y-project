class AddStripeSubscriptionIdToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_column :registrations, :stripe_subscription_id, :string
  end
end
