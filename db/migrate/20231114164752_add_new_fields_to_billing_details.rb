class AddNewFieldsToBillingDetails < ActiveRecord::Migration[7.0]
  def change
    add_column :billing_details, :phone, :string
    add_column :billing_details, :name, :string
  end
end
