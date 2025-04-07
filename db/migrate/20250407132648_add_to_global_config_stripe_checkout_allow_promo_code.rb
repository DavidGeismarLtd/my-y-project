class AddToGlobalConfigStripeCheckoutAllowPromoCode < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :stripe_checkout_allow_promo_code, :boolean, default: true
  end
end
