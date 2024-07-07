class RenameInvoiceAttrs < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :to_contact_email, :string
    add_column :invoices, :to_contact_phone, :string
    add_column :billing_details, :contact_email, :string
    add_column :billing_details, :contact_phone, :string
  end
end
