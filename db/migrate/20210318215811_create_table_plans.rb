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

    [
      { name: :basic, price_in_cents: 99*100 },
      { name: :essential, price_in_cents:  199*100 },
      { name: :premium, price_in_cents: 200*100 }
    ].each do |plan|
      Plan.create(plan)
    end
  end
end
