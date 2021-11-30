class RemoveLocaleFromShop < ActiveRecord::Migration[6.1]
  def change
    remove_column :shops, :locale, :string, default: 'fr'
    remove_column :shops, :default, :boolean, default: true
  end
end
