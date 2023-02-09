class AddStripeInvoicecingToGlobalConfigs < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :stripe_invoicing, :boolean, default: false
  end
end
