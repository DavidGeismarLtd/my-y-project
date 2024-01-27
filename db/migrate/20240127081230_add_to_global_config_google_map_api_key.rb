class AddToGlobalConfigGoogleMapApiKey < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :google_map_api_key_ciphertext, :text
  end
end
