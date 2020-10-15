class AddNameToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :first_name, :string, required: true, default: "John"
    add_column :users, :last_name, :string, required: true, default: "Doe"
  end
end
