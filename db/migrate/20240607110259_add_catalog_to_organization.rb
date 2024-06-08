class AddCatalogToOrganization < ActiveRecord::Migration[7.0]
  def change
    add_reference :organizations, :catalog, foreign_key: true
  end
end
