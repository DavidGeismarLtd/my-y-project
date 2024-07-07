class AddInvoiceRequestToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :invoice_request, :boolean, default: false
  end
end
