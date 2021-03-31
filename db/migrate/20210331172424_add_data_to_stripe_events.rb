class AddDataToStripeEvents < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :total_revenue, :integer, default: 0
    add_column :accounts, :current_month_revenue, :integer, default: 0
    add_column :stripe_events, :data, :jsonb, null: false, default: '{}'
    add_index  :stripe_events, :data, using: :gin
  end
end
