class RemoveDeprecatedFromProducts < ActiveRecord::Migration[6.1]
  def change
    remove_column :products, :deprecated, :boolean
    remove_column :products, :publication_status, :string
  end
end
