class CreateAccountsCurrencies < ActiveRecord::Migration[7.0]
  def change
    create_table :accounts_currencies do |t|
      t.references :account, null: false, foreign_key: true
      t.references :currency, null: false, foreign_key: true
      t.boolean :default, null: false, default: false
      t.index [:account_id, :currency_id], unique: true

      t.timestamps
    end

    Account.find_each do |account|
      default_currency = Currency.find_by(code: account.default_currency_code.upcase)
      AccountsCurrency.create(account: account, currency: default_currency, default: true)
    end
    remove_column :shops, :currency, :string
  end
end
