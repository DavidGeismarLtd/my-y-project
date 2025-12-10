class MakeLineItemPolymorphic < ActiveRecord::Migration[7.0]
  def change
    add_reference :line_items, :line_itemable, polymorphic: true, index: true
    remove_reference :line_items, :quote, index: true
  end
end
