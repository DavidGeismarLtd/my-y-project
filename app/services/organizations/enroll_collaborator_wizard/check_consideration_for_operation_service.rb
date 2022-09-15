module Organizations
  module EnrollCollaboratorWizard
    class CheckConsiderationForOperationService < ApplicationService
      attr_accessor(
        :organization,
        :products
      )

      def initialize(organization:, products:)
        self.organization = organization
        self.products = products
        super()
      end

      def call
        if organization.management_mode_budget?
          enough_budget_for_operation?
        elsif organization.management_mode_buy?
          enough_credits_for_operation?
        end
      end

      private

      def enough_budget_for_operation?
        current_total_budget >= total_budget_for_operation
      end

      def enough_credits_for_operation?
        products.each do |product|
          next if product.stripe_checkout_mode_free
          return false unless organization.valid_credits_for(product)
        end
        true
      end

      def current_total_budget
        organization.training_budget_total_cents
      end

      def total_budget_for_operation
        products.reduce(0) do |total, product|
          total + product_price(product)
        end
      end

      def product_price(product)
        product.stripe_checkout_mode_free? ? 0 : product.price_without_tax_cents
      end
    end
  end
end
