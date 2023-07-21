class UpdateIsPublishedProducts < ActiveRecord::Migration[7.0]
  def change
    Product.find_each do |product|
      product.skip_sync_stripe = true
      product.is_published = product.publication_status.values.any?
      product.save(validate: false)
    end
  end
end
