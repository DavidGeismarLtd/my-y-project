class MakeLineItemPolymorphic < ActiveRecord::Migration[7.0]
  def change
    add_reference :line_items, :line_itemable, polymorphic: true, index: true

    LineItem.find_each do |line_item|
      line_item.update!(line_itemable_type: "Quote", line_itemable_id: line_item.quote_id)
    end
    remove_reference :line_items, :quote, index: true
  end
end
