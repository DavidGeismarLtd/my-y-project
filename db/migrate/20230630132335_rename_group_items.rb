class RenameGroupItems < ActiveRecord::Migration[7.0]
  def change
    rename_table :group_items, :three_sixty_learning_group_items
    create_table :rise_up_group_items do |t|
      t.references :group, null: false, foreign_key: { to_table: :rise_up_groups }
      t.references :item, polymorphic: true, null: false
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end
  end
end
