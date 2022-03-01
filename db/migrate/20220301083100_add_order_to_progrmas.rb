class AddOrderToProgrmas < ActiveRecord::Migration[6.1]
  def change
    add_column :programs, :order, :integer
  end
end
