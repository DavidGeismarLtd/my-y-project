class AddProductIdToInvoiceItems < ActiveRecord::Migration[6.1]
  def change
    add_reference :invoice_items, :product, foreign_key: true
  end
end
