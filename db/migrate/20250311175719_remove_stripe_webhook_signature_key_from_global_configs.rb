class RemoveStripeWebhookSignatureKeyFromGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    remove_column :global_configs, :stripe_webhook_signature_ciphertext, :text
    add_column :global_configs, :test_stripe_webhook_signature_ciphertext, :text
    add_column :global_configs, :live_stripe_webhook_signature_ciphertext, :text
  end
end
