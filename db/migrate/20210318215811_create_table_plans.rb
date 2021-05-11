class CreateTablePlans < ActiveRecord::Migration[6.0]
  def change
    create_table :plans do |t|
      t.integer :price_in_cents
      t.string :name
      t.timestamps
    end
    create_table :plans_subscriptions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :plan, null: false, foreign_key: true
      t.string :gcl_mandate_id
      t.string :gcl_subscription_id

      t.timestamps
    end
  end
end
