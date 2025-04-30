class AddMoodleJwtKeysToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :moodle_jwt_private_key_pem_ciphertext, :text
    add_column :global_configs, :moodle_jwt_public_key_pem,  :text
  end
end