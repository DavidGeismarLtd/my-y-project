class MigrateStripeProducts < ActiveRecord::Migration[6.1]
  def change
    # Product.publication_status_published.find_each do |published_product|
    #   Mobility.with_locale published_product.account.default_locale do
    #     published_product.update_columns(
    #       stripe_product_name: published_product.yunoo_title[0..249],
    #       stripe_product_description: Nokogiri::HTML(published_product.description).text[0..249]
    #     )
    #     # description should be parsed with nokogiri
    #     # creates the stripe_product
    #     published_product.save(validate: false)
    #   end
    # end
  end
end
