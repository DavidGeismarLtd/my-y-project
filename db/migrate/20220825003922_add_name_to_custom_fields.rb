class AddNameToCustomFields < ActiveRecord::Migration[6.1]
  def change
    add_column :custom_fields, :name, :string
    add_index :custom_fields, [:name, :account_id], unique: true
  end
end
