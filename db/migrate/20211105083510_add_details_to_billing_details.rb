class AddDetailsToBillingDetails < ActiveRecord::Migration[6.0]
  def change
    add_column :billing_details, :invoice_prefix, :string
    add_column :billing_details, :current_increment, :integer, default: 0
    add_column :invoices, :number, :string
  end
end
