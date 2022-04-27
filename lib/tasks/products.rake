
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :products do
  desc 'update products on stripe'
  task resave_for_sale: :environment do
    Product.for_sale.find_each do |product|
      product.save
    end
  end
end
