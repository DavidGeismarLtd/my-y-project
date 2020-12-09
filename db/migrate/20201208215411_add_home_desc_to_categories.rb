class AddHomeDescToCategories < ActiveRecord::Migration[6.0]
  def change
    add_column :categories, :home_description, :text
  end
end
