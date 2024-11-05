class AddAdminPrimaryColorToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :admin_primary_color, :string, default: '#2E3463'
  end
end
