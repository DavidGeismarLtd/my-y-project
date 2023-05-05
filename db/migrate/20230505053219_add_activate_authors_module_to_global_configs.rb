class AddActivateAuthorsModuleToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :activate_authors_module, :boolean, default: false
  end
end
