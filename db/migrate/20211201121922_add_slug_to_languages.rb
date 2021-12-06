class AddSlugToLanguages < ActiveRecord::Migration[6.1]
  def change
    add_column :languages, :slug, :string
    add_index :languages, :slug, unique: true
  end
end
