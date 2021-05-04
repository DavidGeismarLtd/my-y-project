class AddDefaultLmsImageUrlToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :default_lms_image_url, :string
  end
end
