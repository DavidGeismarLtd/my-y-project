class CreateLanguageProducts < ActiveRecord::Migration[6.1]
  def change
    create_table :languages_products do |t|
      t.references :language, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
    end

    ActiveRecord::Base.connection.execute('select * from languages_programs').each do |language_program|
      program = Program.find(language_program['program_id'])
      product = program.active_product
      if product
        LanguagesProduct.create(
          product_id: product.id,
          language_id: language_program['language_id']
        )
      end
    end
  end
end
