class AddFirsNameLastNameToInvoices < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :to_first_name, :string
    add_column :invoices, :to_last_name, :string
    add_column :invoices, :to_company_name, :string
    add_column :invoices, :to_contact_first_name, :string
    add_column :invoices, :to_contact_last_name, :string
    add_column :billing_details, :first_name, :string
    add_column :billing_details, :last_name, :string
    add_column :billing_details, :contact_first_name, :string
    add_column :billing_details, :contact_last_name, :string
  end
end
