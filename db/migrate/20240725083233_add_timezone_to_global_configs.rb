class AddTimezoneToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :timezone, :string, default: 'UTC', null: false
  end
end
