class RemoveEnableSignupsFromGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    remove_column :global_configs, :enable_sign_ups, :boolean, default: true, null: false
  end
end
