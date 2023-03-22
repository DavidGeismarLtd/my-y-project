class RenameThreeSixtyProductTables < ActiveRecord::Migration[7.0]
  def change
    remove_index :products_sessions, :session_id
    rename_table :products_sessions, :products_three_sixty_learning_sessions
    add_index :products_three_sixty_learning_sessions, :session_id, name: "index_products_360_sessions_on_session_id"

    remove_index :products_path_sessions, :path_session_id
    rename_table :products_path_sessions, :products_three_sixty_learning_path_sessions
    add_index :products_three_sixty_learning_path_sessions, :path_session_id, name: "index_products_360_path_sessions_on_path_session_id"

    create_table :products_rise_up_sessions do |t|
      t.references :account, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :rise_up_session, null: false, foreign_key: true
      t.timestamps
    end
  end
end
