class CreateInvoiceItems < ActiveRecord::Migration[6.0]
  def change
    create_table :invoice_items do |t|
      t.string :description
      t.integer :amount_subtotal_cents
      t.string :currency
      t.integer :quantity
      t.decimal :vat_rate
      t.references :invoice, null: false, foreign_key: true
      t.timestamps
    end
  end
end
