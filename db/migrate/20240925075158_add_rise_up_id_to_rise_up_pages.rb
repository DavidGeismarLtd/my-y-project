class AddRiseUpIdToRiseUpPages < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_pages, :rise_up_id, :string
    add_index :rise_up_pages, :rise_up_id, unique: true  # Add a unique index for rise_up_id
  end
end
