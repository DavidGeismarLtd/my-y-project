class AddCatalogToOrganization < ActiveRecord::Migration[7.0]
  def change
    add_reference :organizations, :catalog, foreign_key: true
    Organization.find_each do |organization|
      catalog = organization.account.default_catalog
      organization.update!(catalog: catalog)
    end
  end
end
