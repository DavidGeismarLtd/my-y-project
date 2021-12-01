class AddMaintenanceMessageToGlobalConfigs < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :maintenance_message, :text
  end
end
