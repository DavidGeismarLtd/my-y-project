class RemoveGroups < ActiveRecord::Migration[6.0]
  def change
    drop_table :groups
    remove_column :programs, :group_id
  end
end
