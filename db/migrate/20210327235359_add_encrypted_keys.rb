class AddEncryptedKeys < ActiveRecord::Migration[6.0]
  def change
    remove_column :global_configs, :learning_company_id
    remove_column :global_configs, :learning_api_key
    add_column :global_configs, :learning_api_key_ciphertext, :text
    add_column :global_configs, :learning_company_id_ciphertext, :text
  end
end
