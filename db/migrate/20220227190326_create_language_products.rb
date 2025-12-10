class CreateLanguageProducts < ActiveRecord::Migration[6.1]
  def change
    create_table :languages_products do |t|
      t.references :language, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
    end
  end
end
