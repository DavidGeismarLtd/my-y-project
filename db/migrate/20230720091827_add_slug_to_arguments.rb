class AddSlugToArguments < ActiveRecord::Migration[7.0]
  def change
    add_column :arguments, :identifier, :string
    remove_column :arguments, :description
    add_index :arguments, [:identifier, :account_id], unique: true
  end
end
