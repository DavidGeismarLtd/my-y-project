module StripeResource
  module Product
    extend ActiveSupport::Concern
    class_methods do
      def import_from_stripe
        Stripe.api_key = ENV.fetch('STRIPE_ACCOUNT_SECRET_KEY')
        Stripe::Product.list
      end

      def create_or_update_from_stripe(stripe_product)
        existing_product = find_by_stripe_id(stripe_product.id)
        if existing_product
          existing_product.update_attribute('stripe_data', stripe_product)
        else
          create_from_stripe(stripe_product)
        end
      end

      def create_from_stripe(stripe_product)
        create!(
          stripe_data: stripe_product
        )
      end

      def find_by_stripe_id(stripe_product_id)
        where(
          'stripe_data @> ?',
          { _id: stripe_product_id }.to_json
        ).first
      end
    end
  end
end
