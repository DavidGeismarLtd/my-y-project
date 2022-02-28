class MigrateTranslatableFieldsFromProgramToProducts < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  def up
    ActiveRecord::Base.transaction do
      Program.find_each do |program|
        product = program.active_product
        if product
          ActiveRecord::Base.connection.execute(
            sanitize_sql_array([
              "UPDATE mobility_text_translations
              SET translatable_type='Product', translatable_id='?'
              where translatable_type = 'Program' AND translatable_id = ?",
              product.id,
              program.id
            ])
          )
          ActiveRecord::Base.connection.execute(
            sanitize_sql_array([
              "UPDATE mobility_string_translations
              SET translatable_type='Product', translatable_id='?'
              where translatable_type = 'Program' AND translatable_id = ?",
               product.id,
               program.id
             ])
           )
        end
      end
    end
  end

  def down
    ActiveRecord::Base.transaction do
      program.find_each do |program|
        product = program.active_product
        if product
          ActiveRecord::Base.connection.execute(
            sanitize_sql_array([
              "UPDATE mobility_text_translations
              SET translatable_type='Program', translatable_id='?'
              where translatable_type = 'Product' AND translatable_id = ?",
              program.id,
              product.id
            ])
          )
          ActiveRecord::Base.connection.execute(
            sanitize_sql_array([
              "UPDATE mobility_string_translations
              SET translatable_type='Program', translatable_id='?'
              where translatable_type = 'Product' AND translatable_id = ?",
               program.id,
               product.id
             ])
           )
         end
      end
    end
  end
end
