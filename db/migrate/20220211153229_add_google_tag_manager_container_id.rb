class AddGoogleTagManagerContainerId < ActiveRecord::Migration[6.1]
  def change
    add_column :global_configs, :google_tag_manager_container_id, :string
    remove_column :global_configs, :google_analytics_account_id
    remove_column :global_configs, :google_analytics_measurement_id
  end
end
