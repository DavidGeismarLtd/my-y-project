class AddMultilingualToOrganizations < ActiveRecord::Migration[7.2]
  def change
    add_column :organizations, :multilingual, :boolean, default: false
  end
end
