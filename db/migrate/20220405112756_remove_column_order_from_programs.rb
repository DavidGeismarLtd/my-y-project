class RemoveColumnOrderFromPrograms < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :order
  end
end
