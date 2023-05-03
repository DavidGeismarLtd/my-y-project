class AddNoImageToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :display_image, :boolean, default: true
  end
end
