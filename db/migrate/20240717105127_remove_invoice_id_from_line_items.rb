class RemoveInvoiceIdFromLineItems < ActiveRecord::Migration[7.0]
  def change
    # remove foreign key
    remove_foreign_key :line_items, :invoices

    remove_reference :line_items, :invoice, index: true
  end
end
