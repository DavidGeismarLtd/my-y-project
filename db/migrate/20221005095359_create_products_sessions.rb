class CreateProductsSessions < ActiveRecord::Migration[6.1]
  def change
    create_table :products_sessions do |t|
     t.references :product
     t.references :session
     t.references :account
     t.timestamps
   end
  end
end
