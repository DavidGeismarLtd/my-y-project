class CreateLanguages < ActiveRecord::Migration[6.0]
  def change
    create_table :languages do |t|
      t.string :code
      t.string :name
      t.timestamps null: false
    end
  end
end
