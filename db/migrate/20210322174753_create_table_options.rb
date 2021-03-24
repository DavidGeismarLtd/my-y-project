class CreateTableOptions < ActiveRecord::Migration[6.0]
  def change
    create_table :app_options do |t|
      t.string :name
      t.integer :price_in_cents
      t.timestamps
    end
    AppOption.create(
      name: 'website',
      price_in_cents: 79*100,
    )
    create_table :app_options_subscriptions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :app_option, null: false, foreign_key: true
      t.string :status, default: 'active'

      t.timestamps
    end
  end
end
