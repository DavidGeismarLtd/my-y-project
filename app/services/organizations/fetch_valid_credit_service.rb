module Organizations
  class FetchValidCreditService < ApplicationService
    def initialize(product_id:, organization_id:, learning_item_global_id:, collaborator_id:)
      @product_id = product_id
      @organization_id = organization_id
      @collaborator_id = collaborator_id
      @learning_item_global_id = learning_item_global_id
    end

    def call
      return nil if product.stripe_checkout_mode_free?

      @credit = OrganizationCredit.find_by(
        organization_id: @organization_id,
        status: 'valid',
        product_id: @product_id
      )

      return @credit if @credit

      raise Exceptions::InsufficientCreditErrorForOperation.new(
        'unsufficient credit',
        collaborator,
        learning_item
      )
    end

    private

    def product
      @product ||= Product.find(@product_id)
    end

    def collaborator
      @collaborator ||= Collaborator.find(@collaborator_id)
    end

    def learning_item
      @learning_item ||= GlobalID::Locator.locate(@learning_item_global_id)
    end
  end
end
