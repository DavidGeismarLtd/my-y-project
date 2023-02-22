class RemoveAllUnecessaryFields < ActiveRecord::Migration[6.0]
  def change
    drop_table :addresses
    # remove_reference :programs, :category, index: true
    remove_column :products, :stripe_data
  end
end
