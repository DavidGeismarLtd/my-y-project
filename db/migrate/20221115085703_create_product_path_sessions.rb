class CreateProductPathSessions < ActiveRecord::Migration[6.1]
  def change
    create_table :products_path_sessions do |t|
     t.references :product
     t.references :path_session
     t.references :account
     t.timestamps
   end
  end
end
