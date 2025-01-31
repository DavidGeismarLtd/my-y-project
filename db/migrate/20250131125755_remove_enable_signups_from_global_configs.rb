class RemoveEnableSignupsFromGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    GlobalConfig.where(enable_sign_ups: false).each do |gc|
      catalog = gc.account.default_catalog
      catalog.update!(allow_user_signup: false)
    end
    remove_column :global_configs, :enable_sign_ups, :boolean, default: true, null: false
  end
end
