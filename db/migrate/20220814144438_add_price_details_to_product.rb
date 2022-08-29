class AddPriceDetailsToProduct < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :display_price_kind, :string, default: 'price_without_tax'
    # add_monetize :products, :price_without_tax, amount: { null: true, default: nil }
  end
end
