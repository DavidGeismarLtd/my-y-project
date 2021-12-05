class RemoveSeoFieldsFromGlobalConfigs < ActiveRecord::Migration[6.1]
  def change
    remove_column :global_configs, :program_index_og_title, :string
    remove_column :global_configs, :program_index_seo_title, :string
    remove_column :global_configs, :program_index_og_description, :text
    remove_column :global_configs, :program_index_meta_description, :text
  end
end
