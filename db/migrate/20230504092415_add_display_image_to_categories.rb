class AddDisplayImageToCategories < ActiveRecord::Migration[7.0]
  def change
    add_column :categories, :display_image, :boolean, default: true
  end
end
