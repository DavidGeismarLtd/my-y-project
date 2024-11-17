class AddCatalogModeToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :catalog_mode, :string, default: 'single'
  end
end
