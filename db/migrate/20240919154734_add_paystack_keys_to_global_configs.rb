class AddPaystackKeysToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :live_paystack_public_key_ciphertext, :text
    add_column :global_configs, :live_paystack_private_key_ciphertext, :text
    add_column :global_configs, :test_paystack_public_key_ciphertext, :text
    add_column :global_configs, :test_paystack_private_key_ciphertext, :text
    add_column :products, :paystack_test_product_id, :string
    add_column :products, :paystack_live_product_id, :string
    add_column :products, :paystack_product_name, :string
    add_column :products, :paystack_product_description, :string
  end
end
