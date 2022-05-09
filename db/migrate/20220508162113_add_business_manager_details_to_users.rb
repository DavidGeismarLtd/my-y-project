class AddBusinessManagerDetailsToUsers < ActiveRecord::Migration[6.1]
  def change
    add_column :users, :company, :string
    add_column :users, :role, :string
    add_column :users, :phone, :string
  end
end
