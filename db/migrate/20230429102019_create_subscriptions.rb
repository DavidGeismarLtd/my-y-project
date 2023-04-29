class CreateSubscriptions < ActiveRecord::Migration[7.0]
  def change
    create_table :subscriptions do |t|
      t.belongs_to :account, null: false, foreign_key: true
      t.string :stripe_id, null: false
      t.jsonb :stripe_data, null: false, default: '{}'
      t.index :stripe_id, unique: true
      t.timestamps
    end
  end
end
