class RemovePlansAndPlansSubscriptions < ActiveRecord::Migration[7.0]
  def change
    drop_table :plans_subscriptions
    drop_table :plans
  end
end
