class AddAccessTypeToCatalogs < ActiveRecord::Migration[7.0]
  def change
    add_column :catalogs, :access_type, :string, default: "public", null: false
  end
end
