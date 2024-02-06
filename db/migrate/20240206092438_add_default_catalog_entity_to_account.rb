class AddDefaultCatalogEntityToAccount < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :default_catalog_entity, :string, null: false, default: 'product'
  end
end
