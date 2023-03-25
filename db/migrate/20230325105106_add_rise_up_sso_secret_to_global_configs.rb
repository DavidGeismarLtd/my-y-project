class AddRiseUpSsoSecretToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :rise_up_sso_secret_ciphertext, :text
  end
end
