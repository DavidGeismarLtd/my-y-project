class CreateEntities < ActiveRecord::Migration[7.0]
  def change
    create_table :entities do |t|
      t.string :name
      t.string :slug
      t.string :color
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end
  end
end
