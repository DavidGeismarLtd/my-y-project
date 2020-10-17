class AddPublishedToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :published, :boolean, default: false
  end
end
