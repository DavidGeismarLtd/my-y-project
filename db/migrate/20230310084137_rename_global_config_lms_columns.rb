class RenameGlobalConfigLmsColumns < ActiveRecord::Migration[7.0]
  def change
    rename_column :global_configs, :learning_api_key_ciphertext, :three_sixty_learning_api_key_ciphertext
    rename_column :global_configs, :learning_company_id_ciphertext, :three_sixty_learning_company_id_ciphertext
    rename_column :global_configs, :learning_sso_secret_ciphertext, :three_sixty_learning_sso_secret_ciphertext
    rename_column :global_configs, :lms_base_url, :three_sixty_learning_base_url
  end
end
