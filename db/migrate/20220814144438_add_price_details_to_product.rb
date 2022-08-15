class AddPriceDetailsToProduct < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :display_price_kind, :string
    add_monetize :products, :price_without_tax
  end
end
