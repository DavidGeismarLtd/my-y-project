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
        return true if product.acquisition_mode_free?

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
        Organizations::EnrollCollaboratorsWizard::CheckSufficientBudgetForOperationService.call(
          organization:,
          requested_seats_count: collaborator_ids.count,
          product:
        )
      end

      def enough_credits_for_operation?
        Organizations::EnrollCollaboratorsWizard::CheckSufficientCreditsForOperationService.call(
          organization:,
          requested_seats_count: collaborator_ids.count,
          product:
        )
      end
    end
  end
end
