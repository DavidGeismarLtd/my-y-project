class AddActiveDurationFilterToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :active_duration_filter, :boolean, default: false
  end
end
