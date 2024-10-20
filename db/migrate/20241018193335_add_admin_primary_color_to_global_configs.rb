class AddAdminPrimaryColorToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :admin_primary_color, :string, default: '#104C81'
  end
end
