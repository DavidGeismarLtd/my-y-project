class AddMetaFieldsForCataloguePage < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :program_index_seo_title, :string
    add_column :global_configs, :program_index_meta_description, :text
  end
end
