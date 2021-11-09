class CreateInvoices < ActiveRecord::Migration[6.0]
  def change
    create_table :invoices do |t|
      t.string :from_company_name
      t.string :from_tax_number
      t.string :from_line_1
      t.string :from_line_2
      t.string :from_city
      t.string :from_country
      t.string :from_postal_code
      t.string :from_email
      t.string :to_full_name
      t.string :to_line_1
      t.string :to_line_2
      t.string :to_city
      t.string :to_country
      t.string :to_postal_code
      t.string :to_email
      t.string :to_phone
      t.string :status
      t.string :to_tax_number
      t.integer :amount_tax_cents
      t.integer :amount_subtotal_cents
      t.integer :amount_total_cents
      t.string :currency
      t.references :user, null: false, foreign_key: true
      t.references :payment_transaction, null: false, foreign_key: true
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end

    create_table :billing_details do |t|
      t.boolean :send_invoice_after_checkout, default: false
      t.string :company_name
      t.string :line_1_address
      t.string :line_2_address
      t.string :city
      t.string :country
      t.string :email
      t.string :postal_code
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end
    Account.find_each do |account|
      bd = BillingDetail.new(account: account)
      bd.save(validate: false) unless account.billing_detail
    end
    add_reference :payment_transactions, :user, index: true
  end
end
