class AddShowEnterpriseBannerToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :show_enterprise_banner, :boolean, default: true
  end
end
