class CreateInvoices < ActiveRecord::Migration[6.0]
  def change
    create_table :invoices do |t|
      t.string :sellsy_id
      t.string :sellsy_pdf_link
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
