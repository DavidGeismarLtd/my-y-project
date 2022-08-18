class AddPriceWithoutTaxToProducts < ActiveRecord::Migration[6.1]
  def change
    add_monetize :products, :price_without_tax, amount: { null: true, default: nil }
  end
end
