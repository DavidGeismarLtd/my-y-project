class AddStatusToAccount < ActiveRecord::Migration[6.0]
  def change
    add_column :plans_subscriptions, :status, :string, default: 'active'
  end
end
