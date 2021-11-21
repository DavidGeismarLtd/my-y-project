class RemoveDefaultLmsImageUrl < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :default_lms_image_url
  end
end
