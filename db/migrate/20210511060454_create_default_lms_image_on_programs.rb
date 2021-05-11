class CreateDefaultLmsImageOnPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :default_lms_image, :jsonb, null: false, default: '{}'
  end
end
