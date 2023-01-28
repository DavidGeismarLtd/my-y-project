class AddSlugToCategories < ActiveRecord::Migration[7.0]
  def change
    add_column :categories, :slug, :string
    add_index :categories, [:slug, :account_id], unique: true
  end
end
