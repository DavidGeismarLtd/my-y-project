class RemoveLocaleFromShops < ActiveRecord::Migration[6.1]
  def change
    remove_column :shops, :locale, :string
  end
end
