module Stripe
  module Quotes
    class TieredUnitAmountCalculator < ApplicationService
      attr_accessor :product, :quantity

      def initialize(product:, quantity:)
        self.product = product
        self.quantity = quantity
      end

      def call
        calculate_unit_amount
      end

      private

      def calculate_unit_amount
        product.price_tiers.each do |tier|
          if tier['min'] <= quantity.to_i && (tier['max'].nil? || quantity.to_i <= tier['max'])
            return tier['price_without_tax_cents']
          end
        end

        raise 'No tier found'
      end
    end
  end
end
