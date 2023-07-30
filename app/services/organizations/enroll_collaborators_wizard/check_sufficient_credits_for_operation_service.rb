module Organizations
  module EnrollCollaboratorsWizard
    class CheckSufficientCreditsForOperationService < ApplicationService
      attr_accessor(
        :organization,
        :product,
        :requested_seats_count
      )

      def initialize(organization:, requested_seats_count:, product:)
        self.organization = organization
        self.product = product
        self.requested_seats_count = requested_seats_count
        super()
      end

      def call
        return true if product.acquisition_mode_free?

        binding.pry
        (valid_credits_for_product_count >= requested_seats_count) ||
          (valid_universal_credits_count >= requested_seats_count)
      end

      private

      def valid_universal_credits_count
        organization.valid_universal_credits.count
      end

      def valid_credits_for_product_count
        organization.valid_credits_for(product).count
      end
    end
  end
end
