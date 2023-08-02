class RenameShowEnterpriseBanner < ActiveRecord::Migration[7.0]
  def change
    rename_column :global_configs, :show_enterprise_banner, :enable_sign_ups
  end
end
