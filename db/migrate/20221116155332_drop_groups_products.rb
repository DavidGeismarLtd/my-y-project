class DropGroupsProducts < ActiveRecord::Migration[6.1]
  def change
    drop_table :groups_products
  end
end
