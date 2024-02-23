class ShowPrice < ActiveRecord::Migration[7.0]
  def change
    change_column_default :products, :show_price_details, true
  end
end
