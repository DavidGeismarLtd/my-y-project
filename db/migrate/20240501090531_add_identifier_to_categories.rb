class AddIdentifierToCategories < ActiveRecord::Migration[7.0]
  def up
    add_column :categories, :identifier, :string
  end

  def down
    remove_column :categories, :identifier
  end
end