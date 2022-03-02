class AddStripePricingToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :stripe_pricing, :string
  end
end
