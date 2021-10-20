class CreateInvoiceItems < ActiveRecord::Migration[6.0]
  def change
    create_table :invoice_items do |t|
      t.string :name
      t.string :description
      t.decimal :unit_price
      t.integer :qty
      t.decimal :vat_rate
      t.references :invoice, null: false, foreign_key: true
      t.timestamps
    end
  end
end
