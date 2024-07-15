class AllowNullCatalogIdInOrganizations < ActiveRecord::Migration[7.0]
  def change
    change_column_null :organizations, :catalog_id, true
  end
end
