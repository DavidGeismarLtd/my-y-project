class CreateEntitiesProducts < ActiveRecord::Migration[7.0]
  def change
    create_table :entities_products do |t|
      t.references :account, null: false, foreign_key: true
      t.belongs_to :product
      t.belongs_to :entity
      t.timestamps
    end
  end
end
