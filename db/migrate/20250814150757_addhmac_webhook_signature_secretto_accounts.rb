class AddhmacWebhookSignatureSecrettoAccounts < ActiveRecord::Migration[7.2]
  def change
    add_column :accounts, :rise_up_hmac_webhook_signature_secret_ciphertext, :text, null: true
  end
end