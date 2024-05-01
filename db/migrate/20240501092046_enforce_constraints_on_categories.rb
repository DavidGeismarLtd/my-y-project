class EnforceConstraintsOnCategories < ActiveRecord::Migration[7.0]
  def change
    change_column :categories, :identifier, :string, null: false
    add_index :categories, [:identifier, :account_id], unique: true
  end
end
