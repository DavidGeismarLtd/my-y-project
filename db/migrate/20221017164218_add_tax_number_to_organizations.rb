class AddTaxNumberToOrganizations < ActiveRecord::Migration[6.1]
  def change
    add_column :organizations, :tax_number, :string
  end
end
