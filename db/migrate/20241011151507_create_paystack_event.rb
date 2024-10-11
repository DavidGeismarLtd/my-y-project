class CreatePaystackEvent < ActiveRecord::Migration[7.0]
  def change
    create_table :paystack_events do |t|
      t.jsonb :data, null: false
      t.datetime :processed_at
      t.references :account, null: false, foreign_key: true
      t.references :invoice, foreign_key: true
      t.references :registration, foreign_key: true
      t.references :subscription, foreign_key: true
      t.string :paystack_event_id

      t.timestamps
    end

    add_index :paystack_events, :paystack_event_id, unique: true
  end
end
