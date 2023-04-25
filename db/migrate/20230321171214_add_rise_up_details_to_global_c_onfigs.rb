class AddRiseUpDetailsToGlobalCOnfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :rise_up_public_api_key_ciphertext, :text
    add_column :global_configs, :rise_up_private_api_key_ciphertext, :text
    add_column :global_configs, :rise_up_base_url, :string
  end
end
