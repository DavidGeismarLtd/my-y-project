class AddMetaDescriptionToPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs, :meta_description, :text
    add_column :programs, :seo_title, :string
  end
end
