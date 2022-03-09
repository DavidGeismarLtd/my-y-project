class AddHeaderVideoToProducts < ActiveRecord::Migration[6.1]
  def change
    Product.skip_callback(:save, :after, :create_or_update_stripe_product)
    Program.where.not(header_video: nil).find_each do |program|
      product = program.active_product
      if product
        Mobility.with_locale product.account.default_locale do
          product.header_video = program.header_video
          product.save
        end
      end
    end
  end
end
