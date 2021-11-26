class AddMaintenanceModeToGlobalConfig < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :maintenance_mode, :boolean, default: false
  end
end
