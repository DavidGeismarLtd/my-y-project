class AddStripeAccountIdToGlobalConfigs < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :stripe_account, :jsonb, null: false, default: '{}'
    add_index  :global_configs, :stripe_account, using: :gin
  end
end
