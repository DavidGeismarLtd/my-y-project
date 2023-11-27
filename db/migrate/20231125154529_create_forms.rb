class CreateForms < ActiveRecord::Migration[7.0]
  def change
    create_table :forms do |t|
      t.references :account, null: false, foreign_key: true
      t.string :name
      t.jsonb :config

      t.timestamps
    end
    add_index :forms, :name, unique: true

  end
end
