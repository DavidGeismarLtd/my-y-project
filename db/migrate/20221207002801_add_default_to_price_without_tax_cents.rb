class AddDefaultToPriceWithoutTaxCents < ActiveRecord::Migration[6.1]
  def change
    change_column_default :products, :price_without_tax_cents, 0
  end
end
