class AddFieldsToBillingDetails < ActiveRecord::Migration[6.0]
  def change
    add_column :billing_details, :company_number, :string
    add_column :billing_details, :tax_number, :string
  end
end
