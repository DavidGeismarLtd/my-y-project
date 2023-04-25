class AddHeaderVideoToProducts < ActiveRecord::Migration[6.1]
  include ActiveRecord::Sanitization::ClassMethods

  def change
    # Product.skip_callback(:save, :after, :sync_stripe_product_price)
    # Program.where.not(header_video: nil).find_each do |program|
    #   product = Product.find_by(
    #     learning_item_type: 'Program',
    #     learning_item_id: program.id,
    #     deprecated: false
    #   )
    #
    #   if product
    #     ActiveRecord::Base.connection.execute(
    #       sanitize_sql_array([
    #         "INSERT INTO mobility_string_translations(locale, key, value, translatable_type, translatable_id, created_at, updated_at)
    #         VALUES (?, ?, ?, ?, ?, ?, ?)",
    #         product.account.default_locale,
    #         'header_video',
    #         program.header_video,
    #         'Product',
    #         product.id,
    #         product.created_at,
    #         Time.now
    #       ])
    #     )
    #   end
    # end
  end
end
# TO TEST
# MobilityStringTranslation.where(
#   key: 'header_video',
#   translatable_type: 'Program',
# ).count == MobilityStringTranslation.where(
#   key: 'header_video',
#   translatable_type: 'Product',
# ).count
