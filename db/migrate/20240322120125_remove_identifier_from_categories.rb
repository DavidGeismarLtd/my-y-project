class RemoveIdentifierFromCategories < ActiveRecord::Migration[7.0]
  def change
    remove_column :categories, :identifier, :string
  end
end
