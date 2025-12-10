class AddAccounTIdToLineItems < ActiveRecord::Migration[7.0]
  def change
    # first add nullable account_id to line_items
    add_column :line_items, :account_id, :bigint, null: true
    change_column_null :line_items, :account_id, false
  end
end
