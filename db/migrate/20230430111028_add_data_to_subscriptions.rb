class AddDataToSubscriptions < ActiveRecord::Migration[7.0]
  def change
    add_reference :subscriptions, :user, foreign_key: true
    add_column :subscriptions, :current_period_start, :datetime
    add_column :subscriptions, :current_period_end, :datetime
    add_column :subscriptions, :canceled_at, :datetime
    add_column :subscriptions, :cancel_at, :datetime
    add_column :subscriptions, :start_date, :datetime
    add_column :subscriptions, :status, :string
  end
end
