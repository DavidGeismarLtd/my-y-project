class AddAccountIdToCatalogsProducts < ActiveRecord::Migration[7.0]
  def change
    # Step 1: Add the column as a nullable integer
    add_column :catalogs_products, :account_id, :bigint

    # Step 2: Populate the new column with data
    CatalogsProduct.find_each do |catalogs_product|
      catalogs_product.update_columns(account_id: catalogs_product.catalog.account_id)
    end

    # Step 3: Add the foreign key constraint
    add_foreign_key :catalogs_products, :accounts

    # Step 4: Make the column non-nullable
    change_column_null :catalogs_products, :account_id, false
  end
end
