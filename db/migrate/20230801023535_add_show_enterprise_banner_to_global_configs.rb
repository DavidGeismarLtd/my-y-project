class AddShowEnterpriseBannerToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :enable_sign_ups, :boolean, default: true
  end
end
