class AddSessionSubscriptionMode < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :session_subscription_mode, :string, default: 'auto'
  end
end
