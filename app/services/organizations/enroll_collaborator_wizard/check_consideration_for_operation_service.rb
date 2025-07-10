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
        else
          raise "Unexpected or nil management mode for #{organization}"
        end
      end

      private

      def enough_budget_for_operation?
        Organizations::EnrollCollaboratorWizard::CheckSufficientBudgetForOperationService.call(
          organization:,
          products:
        )
      end

      def enough_credits_for_operation?
        Organizations::EnrollCollaboratorWizard::CheckSufficientCreditsForOperationService.call(
          organization:,
          products:
        )
      end
    end
  end
end
