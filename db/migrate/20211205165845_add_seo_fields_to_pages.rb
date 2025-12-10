class AddSeoFieldsToPages < ActiveRecord::Migration[6.1]
  def change
    add_column :pages, :meta_description, :text
    add_column :pages, :og_description, :text
    add_column :pages, :seo_title, :text
    add_column :pages, :og_title, :text
  end
end
