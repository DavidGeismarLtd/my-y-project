class AddStripeAccountApiKeyToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :test_stripe_account_api_key_ciphertext, :text
    add_column :global_configs, :live_stripe_account_api_key_ciphertext, :text
  end
end
