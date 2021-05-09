class RemoveAllUnecessaryFields < ActiveRecord::Migration[6.0]
  def change
    drop_table :addresses
    remove_reference :programs, :category, index: true
    drop_table :categories
    drop_table :taggings
    drop_table :tags
    remove_column :products, :stripe_data
  end
end
