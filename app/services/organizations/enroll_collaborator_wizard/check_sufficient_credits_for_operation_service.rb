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

          return false unless organization.has_universal_or_specific_credits_for_product?(product)
        end
        true
      end
    end
  end
end
