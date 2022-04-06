class RemoveFreeFromProducts < ActiveRecord::Migration[6.1]
  def change
    remove_column :products, :free, :boolean
  end
end
