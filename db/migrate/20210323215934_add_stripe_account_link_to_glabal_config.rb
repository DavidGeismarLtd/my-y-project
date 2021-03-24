class AddStripeAccountLinkToGlabalConfig < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :stripe_account_link, :jsonb, null: false, default: '{}'
    add_index  :global_configs, :stripe_account_link, using: :gin
  end
end
