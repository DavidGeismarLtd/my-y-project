class RenameOrderToPositionInProducts < ActiveRecord::Migration[7.0]
  def change
    rename_column :products, :order, :position
    change_column_default :products, :position, from: 0, to: nil
  end
end
