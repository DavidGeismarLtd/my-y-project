module Organizations
  module EnrollCollaboratorWizard
    class CheckSufficientCreditsForOperationService < ApplicationService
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
        products.each do |product|
          next if product.acquisition_mode_free?
          return false unless organization.valid_credits_for(product).present?
        end
        true
      end
    end
  end
end
