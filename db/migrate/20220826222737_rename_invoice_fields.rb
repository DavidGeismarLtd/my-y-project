class RenameInvoiceFields < ActiveRecord::Migration[6.1]
  def change
    rename_column :invoices, :amount_discount_cents, :total_discount_cents
    rename_column :invoices, :amount_subtotal_cents, :total_without_tax_cents
    rename_column :invoices, :amount_tax_cents, :total_tax_cents
    rename_column :invoices, :amount_total_cents, :total_with_tax_cents
  end
end
