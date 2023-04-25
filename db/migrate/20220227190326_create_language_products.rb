class CreateLanguageProducts < ActiveRecord::Migration[6.1]
  def change
    create_table :languages_products do |t|
      t.references :language, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
    end

    # transfers data from language_program to languages_products
    # seems to me that this table should have a primary key
    # CHECK method active_product
    # SHould it be in a separate task ?
    # TODO Drop table language_programs
    # ActiveRecord::Base.connection.execute('select * from languages_programs').each do |language_program|
    #   program = Program.find(language_program['program_id'])
    #   product = Product.find_by(
    #     learning_item_id: program.id,
    #     learning_item_type: 'Program',
    #     deprecated: false
    #   )
    #   if product
    #     LanguagesProduct.create(
    #       product_id: product.id,
    #       language_id: language_program['language_id']
    #     )
    #   end
    # end
  end
end

# LanguagesProduct.count == ActiveRecord::Base.connection.execute('select COUNT(*) from languages_programs')
