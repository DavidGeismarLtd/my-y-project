class MigrateTranslatableFieldsFromProgramToProducts < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  # This migration translatable fields from the Program table to the Product tables
  # it is reversible
  # how do we test it though ?
  # check if method active_product is still ok because
  # we went through Program has_many products to Program has_one product
  def up
    ActiveRecord::Base.transaction do
      Program.find_each do |program|
        product = Product.find_by(
          learning_item_id: program.id,
          learning_item_type: 'Program',
          deprecated: false
        )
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
        product = Product.find_by(
          program_id: program.id,
          deprecated: false
        )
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

# MobilityStringTranslation.where(
#   translatable_type: 'Product',
# ).count == Product.publication_status_published.count * 7
