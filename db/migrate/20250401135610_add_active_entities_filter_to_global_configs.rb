class AddActiveEntitiesFilterToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :active_entities_filter, :boolean, default: false, null: false
  end
end
