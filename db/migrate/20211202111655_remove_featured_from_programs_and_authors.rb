class RemoveFeaturedFromProgramsAndAuthors < ActiveRecord::Migration[6.1]
  def change
    remove_column :authors, :featured, :boolean
    remove_column :programs, :featured, :boolean
  end
end
