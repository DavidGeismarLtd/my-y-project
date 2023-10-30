class AddShowEnterpriseBanner < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :show_enterprise_banner, :boolean, default: false

    GlobalConfig.update_all(show_enterprise_banner: true)
  end
end
