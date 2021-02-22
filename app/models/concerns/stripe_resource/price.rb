module StripeResource
  module Price
    extend ActiveSupport::Concern
    class_methods do
      def import_from_stripe
        Stripe.api_key = ENV.fetch('STRIPE_ACCOUNT_SECRET_KEY')
        Stripe::Price.list
      end

      def create_or_update_from_stripe(stripe_price, product)
        existing_price = find_by_stripe_id(stripe_price.id)
        if existing_price
          existing_price.update_attributes(
            stripe_data: stripe_price,
            product_id: product.id
          )
        else
          create_from_stripe(stripe_price, product)
        end
      end

      def create_from_stripe(stripe_price, product)
        create!(
          stripe_data: stripe_price,
          product: product
        )
      end

      def find_by_stripe_id(stripe_price_id)
        where(
          'stripe_data @> ?',
          { _id: stripe_price_id }.to_json
        ).first
      end
    end
  end
end
