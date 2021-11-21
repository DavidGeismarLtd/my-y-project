class AddOpenGraphMetas < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :program_index_og_title, :string
    add_column :global_configs, :program_index_og_description, :text
    add_column :programs, :og_title, :string
    add_column :programs, :og_description, :text
  end
end
