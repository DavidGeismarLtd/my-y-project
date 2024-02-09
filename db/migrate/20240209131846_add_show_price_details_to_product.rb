class AddShowPriceDetailsToProduct < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :show_price_details, :boolean, default: true
  end
end
