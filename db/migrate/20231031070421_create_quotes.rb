class CreateQuotes < ActiveRecord::Migration[7.0]
  def change
    create_table :quotes do |t|
      t.references :account, null: false, foreign_key: true
      t.string :company_name
      t.string :first_name
      t.string :last_name
      t.string :email
      t.string :stripe_quote_id
      t.string :phone_number
      t.timestamps
    end
  end
end
