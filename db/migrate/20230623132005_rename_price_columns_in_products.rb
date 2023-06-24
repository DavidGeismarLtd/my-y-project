class RenamePriceColumnsInProducts < ActiveRecord::Migration[7.0]
  def change
    rename_column :products, :price_cents, :default_price_with_tax_cents
    rename_column :products, :price_without_tax_cents, :default_price_without_tax_cents
  end
end
