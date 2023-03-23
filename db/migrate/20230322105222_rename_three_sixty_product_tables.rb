class RenameThreeSixtyProductTables < ActiveRecord::Migration[7.0]
  def change
    remove_index :products_sessions, :session_id
    rename_table :products_sessions, :three_sixty_learning_products_sessions
    add_index :three_sixty_learning_products_sessions, :session_id, name: "index_products_360_sessions_on_session_id"
    remove_index :products_path_sessions, :path_session_id
    rename_table :products_path_sessions, :three_sixty_learning_products_path_sessions
    add_index :three_sixty_learning_products_path_sessions, :path_session_id, name: "index_products_360_path_sessions_on_path_session_id"
    create_table :rise_up_products_sessions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :rise_up_session, null: false, foreign_key: true
      t.timestamps
    end
  end
end
