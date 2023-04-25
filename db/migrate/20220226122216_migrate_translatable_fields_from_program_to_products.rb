class MigrateTranslatableFieldsFromProgramToProducts < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods
  # This migration translatable fields from the Program table to the Product tables
  # it is reversible
  # how do we test it though ?
  # check if method active_product is still ok because
  # we went through Program has_many products to Program has_one product
  def up
    # ActiveRecord::Base.transaction do
    #   Program.find_each do |program|
    #     product = Product.find_by(
    #       learning_item_id: program.id,
    #       learning_item_type: 'Program',
    #       deprecated: false
    #     )
    #     if product
    #
    #       results_text = ActiveRecord::Base.connection.execute(
    #         sanitize_sql_array([
    #           "SELECT * FROM mobility_text_translations
    #           where translatable_type = 'Program' AND translatable_id = ?",
    #           program.id
    #         ])
    #       )
    #
    #       results_text.each do |result_text|
    #         ActiveRecord::Base.connection.execute(
    #           sanitize_sql_array([
    #             "INSERT INTO mobility_text_translations(locale, key, value, translatable_type, translatable_id, created_at, updated_at)
    #             VALUES (?, ?, ?, ?, ?, ?, ?)",
    #             result_text['locale'],
    #             result_text['key'],
    #             result_text['value'],
    #             'Product',
    #             product.id,
    #             result_text['created_at'],
    #             Time.now
    #           ])
    #         )
    #       end
    #       # string translations
    #       results_string = ActiveRecord::Base.connection.execute(
    #         sanitize_sql_array([
    #           "SELECT * FROM mobility_string_translations
    #           where translatable_type = 'Program' AND translatable_id = ?",
    #           program.id
    #         ])
    #       )
    #       results_string.each do |result_string|
    #         ActiveRecord::Base.connection.execute(
    #           sanitize_sql_array([
    #             "INSERT INTO mobility_string_translations(locale, key, value, translatable_type, translatable_id, created_at, updated_at)
    #             VALUES (?, ?, ?, ?, ?, ?, ?)",
    #             result_string['locale'],
    #             result_string['key'],
    #             result_string['value'],
    #             'Product',
    #             product.id,
    #             result_string['created_at'],
    #             Time.now
    #           ])
    #         )
    #       end
    #     end
    #   end
    # end
  end

  def down
    # ActiveRecord::Base.transaction do
    #   program.find_each do |program|
    #     product = Product.find_by(
    #       program_id: program.id,
    #       deprecated: false
    #     )
    #     if product
    #       ActiveRecord::Base.connection.execute(
    #         sanitize_sql_array([
    #           "UPDATE mobility_text_translations
    #           SET translatable_type='Program', translatable_id='?'
    #           where translatable_type = 'Product' AND translatable_id = ?",
    #           program.id,
    #           product.id
    #         ])
    #       )
    #       ActiveRecord::Base.connection.execute(
    #         sanitize_sql_array([
    #           "UPDATE mobility_string_translations
    #           SET translatable_type='Program', translatable_id='?'
    #           where translatable_type = 'Product' AND translatable_id = ?",
    #            program.id,
    #            product.id
    #          ])
    #        )
    #      end
    #   end
    # end
  end
end
# rake db:migrate:up VERSION=20220226122216
# published_program_ids = Program.where(publication_status: 'published').pluck(:id)
# results_programs = ActiveRecord::Base.connection.execute("select COUNT(*) from mobility_string_translations WHERE translatable_type = 'Program' AND translatable_id IN (#{published_program_ids.join(", ")})").first["count"]
# results = 370
# results_products = ActiveRecord::Base.connection.execute("select COUNT(*) from mobility_string_translations WHERE translatable_type = 'Product'").first["count"]
# MobilityStringTranslation.where(
#   translatable_type: 'Product',
# ).count == Product.publication_status_published.count * 7
