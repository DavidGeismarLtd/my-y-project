class AddSellsyCatalogItemIdToProducts < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :sellsy_catalog_item_id, :string
  end
end
