class AddLmsNameToCategories < ActiveRecord::Migration[7.0]
  def change
    add_column :categories, :lms_name, :string
  end
end
