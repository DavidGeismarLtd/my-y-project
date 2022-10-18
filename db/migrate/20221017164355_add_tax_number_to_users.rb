class AddTaxNumberToUsers < ActiveRecord::Migration[6.1]
  def change
    add_column :users, :tax_number, :string
  end
end
