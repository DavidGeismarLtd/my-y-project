class RemoveQuoteIdFromInvoices < ActiveRecord::Migration[7.0]
  def change
    # remove foreign key
    remove_foreign_key :invoices, :quotes
  end
end
