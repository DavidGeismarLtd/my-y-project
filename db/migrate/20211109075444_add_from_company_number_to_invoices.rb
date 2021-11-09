class AddFromCompanyNumberToInvoices < ActiveRecord::Migration[6.0]
  def change
    add_column :invoices, :from_company_number, :string
  end
end
