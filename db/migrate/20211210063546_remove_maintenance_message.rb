class RemoveMaintenanceMessage < ActiveRecord::Migration[6.1]
  def change
    remove_column :global_configs, :maintenance_message, :text
  end
end
