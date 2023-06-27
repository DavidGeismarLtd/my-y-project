class AddMulticurrency < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :price_cents_currencies, :jsonb
  end
end
