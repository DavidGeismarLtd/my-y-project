class AddAuthorToProducts < ActiveRecord::Migration[7.0]
  def change
    add_reference(:products, :author, foreign_key: true)
    Product.find_each do |product|
      product.skip_sync_stripe = true
      if product&.learning_item&.author
        product.author = product&.learning_item&.author
        product.save(validate: false)
      end
    end
  end
end
