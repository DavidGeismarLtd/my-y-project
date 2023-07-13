class AddIsPublishedToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :is_published, :boolean, default: false
    Product.find_each do |product|
      product.skip_sync_stripe = true
      product.is_published = product.publication_status.values.any?
      product.save(validate: false)
    end
  end
end
