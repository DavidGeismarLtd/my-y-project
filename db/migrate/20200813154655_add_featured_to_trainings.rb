class AddFeaturedToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :featured, :boolean
  end
end
