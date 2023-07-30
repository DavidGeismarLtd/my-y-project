module Organizations
  module EnrollCollaboratorWizard
    class CheckSufficientBudgetForOperationService < ApplicationService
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
        current_total_budget >= total_budget_for_operation
      end

      private

      def current_total_budget
        organization.training_budget_total_cents
      end

      def total_budget_for_operation
        Product.sum_price_without_tax(products)
      end
    end
  end
end
