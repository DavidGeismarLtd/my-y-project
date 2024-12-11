class AddEnableContactPageInGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :enable_contact_page, :boolean, default: true, null: false
  end
end
