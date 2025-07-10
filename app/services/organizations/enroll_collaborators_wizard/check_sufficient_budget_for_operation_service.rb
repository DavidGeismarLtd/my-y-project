module Organizations
  module EnrollCollaboratorsWizard
    class CheckSufficientBudgetForOperationService < ApplicationService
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
        current_total_budget >= total_demanded_budget
      end

      private

      def total_demanded_budget
        requested_seats_count * product.default_price_without_tax_cents
      end

      def current_total_budget
        organization.training_budget_total_cents
      end
    end
  end
end
