class RemoveCurrencyFromProducts < ActiveRecord::Migration[6.0]
  def change
    remove_column :products, :price_currency, :string
    add_column :global_configs, :shop_currency, :string, default: "EUR", null: false
  end
end
