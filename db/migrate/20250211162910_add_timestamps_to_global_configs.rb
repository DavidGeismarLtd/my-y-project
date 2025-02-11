class AddTimestampsToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_timestamps :global_configs, default: -> { 'CURRENT_TIMESTAMP' }, null: false
  end
end
