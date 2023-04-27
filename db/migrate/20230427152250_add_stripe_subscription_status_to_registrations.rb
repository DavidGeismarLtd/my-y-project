class AddStripeSubscriptionStatusToRegistrations < ActiveRecord::Migration[7.0]
  def change
    add_column :registrations, :stripe_subscription_status, :string
  end
end
