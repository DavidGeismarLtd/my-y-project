class AddToCompanyNumberToInvoice < ActiveRecord::Migration[7.0]
  def change
    add_column :invoices, :to_company_number, :string
  end
end
