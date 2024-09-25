class CreateRiseUpPages < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_pages do |t|
      t.string :path, null: false
      t.string :tab_name, null: false
      # account ref
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end
  end
end
