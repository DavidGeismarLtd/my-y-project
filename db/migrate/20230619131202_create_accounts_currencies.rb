class CreateAccountsCurrencies < ActiveRecord::Migration[7.0]
  def change
    create_table :accounts_currencies do |t|
      t.references :account, null: false, foreign_key: true
      t.references :currency, null: false, foreign_key: true
      t.boolean :default, null: false, default: false
      t.index [:account_id, :currency_id], unique: true

      t.timestamps
    end
    remove_column :shops, :currency, :string
  end
end
