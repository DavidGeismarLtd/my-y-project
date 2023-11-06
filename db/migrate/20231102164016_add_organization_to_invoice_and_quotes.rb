class AddOrganizationToInvoiceAndQuotes < ActiveRecord::Migration[7.0]
  def change
    add_reference :invoices, :organization, foreign_key: true, null: true
    add_reference :quotes, :organization, foreign_key: true, null: true
  end
end
