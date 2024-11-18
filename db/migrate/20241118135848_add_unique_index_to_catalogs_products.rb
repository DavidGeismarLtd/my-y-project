class AddUniqueIndexToCatalogsProducts < ActiveRecord::Migration[7.0]
  def change
    add_index :catalogs_products, %i[catalog_id product_id], unique: true,
                                                             name: 'index_catalogs_products_on_catalog_and_product'
  end
end
