class AddStripeData < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :stripe_data, :jsonb, null: false, default: '{}'
    create_table :prices do |t|
      t.jsonb :stripe_data, null: false, default: '{}'
      t.index :stripe_data, using: :gin
      t.timestamps
      t.references :product, null: false, foreign_key: true
    end
  end
end
