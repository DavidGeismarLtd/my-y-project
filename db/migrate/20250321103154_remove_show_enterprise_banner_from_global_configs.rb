class RemoveShowEnterpriseBannerFromGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    remove_column :global_configs, :show_enterprise_banner, :boolean
  end
end
