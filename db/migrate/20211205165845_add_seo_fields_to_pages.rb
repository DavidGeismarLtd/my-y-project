class AddSeoFieldsToPages < ActiveRecord::Migration[6.1]
  def change
    add_column :pages, :meta_description, :text
    add_column :pages, :og_description, :text
    add_column :pages, :seo_title, :text
    add_column :pages, :og_title, :text
    # Page.where(name: 'catalogue').each do |catalogue_page|
    #   catalogue_page.meta_description = catalogue_page.account.global_config.program_index_meta_description
    #   catalogue_page.og_description = catalogue_page.account.global_config.program_index_og_description
    #   catalogue_page.seo_title = catalogue_page.account.global_config.program_index_seo_title
    #   catalogue_page.og_title = catalogue_page.account.global_config.program_index_og_title
    #   catalogue_page.save!
    # end
  end
end
