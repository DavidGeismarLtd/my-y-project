module Organizations
  module EnrollCollaboratorsWizard
    class CheckConsiderationForOperationService < ApplicationService
      attr_accessor(
        :organization,
        :collaborator_ids,
        :product
      )

      def initialize(organization:, collaborator_ids:, product:)
        self.organization = organization
        self.collaborator_ids = collaborator_ids
        self.product = product
        super()
      end

      def call
        return true if product.stripe_checkout_mode_free?

        if organization.management_mode_budget?
          enough_budget_for_operation?
        elsif organization.management_mode_buy?
          enough_credits_for_operation?
        else
          raise "Unexpected or nil management mode for #{organization}"
        end
      end

      private

      def enough_budget_for_operation?
        current_total_budget >= total_demanded_budget
      end

      def enough_credits_for_operation?
        valid_credits_for_product_count >= collaborator_ids.count
      end

      def valid_credits_for_product_count
        organization.valid_credits_for(product).count
      end

      def total_demanded_budget
        collaborator_ids.count * product.default_price_without_tax_cents
      end

      def current_total_budget
        organization.training_budget_total_cents
      end
    end
  end
end
