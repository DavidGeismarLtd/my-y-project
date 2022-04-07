class AddHeaderVideoToProducts < ActiveRecord::Migration[6.1]
  def change
    # THIS SHOULD PROBABLY BE IN A TASK
    # HOW DO WE TEST IT
    Product.skip_callback(:save, :after, :create_or_update_stripe_product)
    Program.where.not(header_video: nil).find_each do |program|
      product = Product.find_by(
        learning_item_type: 'Program',
        learning_item_id: program.id,
        deprecated: false
      )
      if product
        Mobility.with_locale product.account.default_locale do
          product.header_video = program.header_video
          product.save
        end
      end
    end
  end
end
