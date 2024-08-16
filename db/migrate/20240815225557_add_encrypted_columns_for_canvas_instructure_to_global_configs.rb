    class AddEncryptedColumnsForCanvasInstructureToGlobalConfigs < ActiveRecord::Migration[6.0]
      def change
        add_column :global_configs, :canvas_instructure_public_api_key_ciphertext, :text
        add_column :global_configs, :canvas_instructure_private_api_key_ciphertext, :text
        add_column :global_configs, :canvas_instructure_base_url, :string
        add_column :global_configs, :canvas_instructure_sso_secret_ciphertext, :text
        add_column :global_configs, :canvas_instructure_refresh_token_ciphertext, :text
        add_column :global_configs, :default_canvas_instructure_account_id, :string
        add_column :global_configs, :canvas_oauth_token_ciphertext, :text
      end
    end
