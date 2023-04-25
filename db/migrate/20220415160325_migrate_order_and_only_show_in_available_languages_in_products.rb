class MigrateOrderAndOnlyShowInAvailableLanguagesInProducts < ActiveRecord::Migration[6.1]
  def change
    # Program.find_each do |program|
    #   product = Product.find_by(
    #     learning_item_type: 'Program',
    #     learning_item_id: program.id,
    #     deprecated: false
    #   )
    #   product.update_columns(
    #     order: program.order,
    #     only_show_in_available_languages: program.only_show_in_available_languages
    #   ) if product
    # end
  end
end

# test
# Program.where.not(order: nil).count == Product.where.not(order: nil).count -> OK
# Program.where(only_show_in_available_languages: true).count ==  Product.where(only_show_in_available_languages: true).count -> Ok
# To test
# should be almost the same minus program that didnt have any product associated
# Program.where(publication_status: 'published').count == Product.where(publication_status: 'published').count
# 117 vs 113
# Program.includes(:products).where(products: { learning_item_id: nil }, publication_status: 'published').count == 4
# this is coherent
# how to test
# all registrations should have a product
# unless a registration has no session
# Registration.count == Registration.where.not(product_id: nil).count
#  ok
# test
# LearningItemsSkill.where.not(learning_item_id: nil).count == LearningItemsSkill.count
# ok
# almost the same as some argumentable are sessions
# ArgumentsArgumentable.where(argumentable_type: 'Product').count == ArgumentsArgumentable.count
# ActiveStorage::Attachment.where(record_type: 'Product').count should be positive
# RecommendableProductsRecommendedProduct.count  should be positive
# test all products should have a stripe_id and stripe_price_id
# Delete deprecated_products ?
# TO TEST
# MobilityStringTranslation.where(
#   key: 'header_video',
#   translatable_type: 'Program',
# ).count == MobilityStringTranslation.where(
#   key: 'header_video',
#   translatable_type: 'Product',
# ).count
# TO CHECK BEFORE MIGRATION
# ActiveStorage::Attachment.where(record_type: 'Program').count
# should be equal to ActiveStorage::Attachment.where(record_type: 'Product').count after
# LanguagesProduct.count == ActiveRecord::Base.connection.execute('select COUNT(*) from languages_programs').first['count']
# Mobility::ActiveRecord::StringTranslation .where(
#   translatable_type: 'Product',
# ).count should be
# ActiveRecord::Base.connection.execute("select COUNT(*) from mobility_string_translations where translatable_type = 'Product'")
# Mobility::ActiveRecord::StringTranslation .where(
#   translatable_type: 'Product',
# ).count == Product.publication_status_published.count * 7
