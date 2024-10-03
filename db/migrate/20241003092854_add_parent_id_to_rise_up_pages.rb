class AddParentIdToRiseUpPages < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_pages, :parent_id, :bigint
    add_index :rise_up_pages, :parent_id  # Optional: Add an index to optimize lookups for parent-child relationships

    # Add a foreign key constraint for referential integrity
    add_foreign_key :rise_up_pages, :rise_up_pages, column: :parent_id, on_delete: :nullify
  end
end
