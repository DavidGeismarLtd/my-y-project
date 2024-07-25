class ModifyOrganizationsForeignKey < ActiveRecord::Migration[7.0]
  def change
    # Remove the existing foreign key constraint
    remove_foreign_key :organizations, :catalogs

    # Add the new foreign key constraint with ON DELETE SET NULL
    add_foreign_key :organizations, :catalogs, on_delete: :nullify

    # Change the catalog_id column to allow null values
    change_column_null :organizations, :catalog_id, true
  end

end
