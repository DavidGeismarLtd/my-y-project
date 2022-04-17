class MigrateOrderAndOnlyShowInAvailableLanguagesInProducts < ActiveRecord::Migration[6.1]
  def change
    Program.find_each do |program|
      product = Product.find_by(
        learning_item_type: 'Program',
        learning_item_id: program.id,
        deprecated: false
      )
      product.update_columns(
        order: program.order,
        only_show_in_available_languages: program.only_show_in_available_languages
      ) if product
    end
  end
end

# test
# Program.where.not(order: nil).count == Product.where.not(order: nil).count
# Program.where(only_show_in_available_languages: true).count ==  Product.where(only_show_in_available_languages: true).count
# To test
# should be almost the same minus program that didnt have any product associated
# Program.where(publication_status: 'published').count == Product.where(publication_status: 'published').count
# how to test
# all registrations should have a product
# unless a registration has no session
# Registration.count == Registration.where.not(product_id: nil).count
# test
# LearningItemsSkill.where.not(learning_item_id: nil).count == LearningItemsSkill.count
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
# LanguagesProduct.count == ActiveRecord::Base.connection.execute('select COUNT(*) from languages_programs')
# MobilityStringTranslation.where(
#   translatable_type: 'Product',
# ).count should be
# MobilityStringTranslation.where(
#   translatable_type: 'Product',
# ).count == Product.publication_status_published.count * 7
