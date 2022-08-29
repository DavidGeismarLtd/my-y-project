class RenameInvoiceItemsFields < ActiveRecord::Migration[6.1]
  def change
    rename_column :invoice_items, :amount_subtotal_cents, :total_without_tax_cents
  end
end
