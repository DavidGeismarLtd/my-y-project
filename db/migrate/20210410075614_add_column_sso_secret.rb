class AddColumnSsoSecret < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :learning_sso_secret_ciphertext, :text
  end
end
