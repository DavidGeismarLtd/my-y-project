class AddActiveSocialMediaLoginButtonsToGlobalConfig < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :active_google_login, :boolean, default: false
    add_column :global_configs, :active_facebook_login, :boolean, default: false
  end
end
