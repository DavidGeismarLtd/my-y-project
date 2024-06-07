class AddCatalogToOrganization < ActiveRecord::Migration[7.0]
  def change
    add_reference :catalogs, :organization, foreign_key: true
  end
end
