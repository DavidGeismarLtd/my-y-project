class AddStripeWebhookSignatureToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :stripe_webhook_signature_ciphertext, :text
  end
end
