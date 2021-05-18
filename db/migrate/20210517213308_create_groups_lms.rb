class CreateGroupsLms < ActiveRecord::Migration[6.0]
  def change
    create_table :groups do |t|
      t.references :account, null: false, foreign_key: true
      t.jsonb :lms_data, null: false, default: '{}'
      t.index :lms_data, using: :gin
      t.timestamps
    end

    create_table :group_items do |t|
      t.references :account, null: false, foreign_key: true
      t.string :item_type
      t.integer :item_id
      t.references :group, null: false, foreign_key: true
      t.timestamps
    end
  end
end
