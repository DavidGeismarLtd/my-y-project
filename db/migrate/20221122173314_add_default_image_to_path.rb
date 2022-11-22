class AddDefaultImageToPath < ActiveRecord::Migration[6.1]
  def change
    add_column :paths, :default_lms_image, :jsonb, null: false, default: '{}'
  end
end
