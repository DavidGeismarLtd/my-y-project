class RemoveSlugFromPrograms < ActiveRecord::Migration[6.1]
  def up
    remove_column :programs, :slug
  end

  def down
    add_column :programs, :slug, :string
  end
end
