class DropPublicationStatusColumn < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :publication_status, :string
    remove_column :products, :publication_status, :string
    remove_column :programs, :only_show_in_available_languages, :boolean
    remove_column :products, :only_show_in_available_languages, :boolean
  end
end
