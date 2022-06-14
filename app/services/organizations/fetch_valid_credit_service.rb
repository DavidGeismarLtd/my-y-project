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
        unsufficient_credit_error_message(collaborator),
        collaborator,
        learning_item
      )
    end

    private

    def unsufficient_credit_error_message(collaborator)
      if learning_item.is_a?(Session)
        return "Insufficient credits to register #{collaborator.full_name} to #{product.yunoo_title} (#{learning_item.startDate} - #{learning_item.endDate})"
      end

      "Insufficient credits to register #{collaborator.full_name} to #{product.yunoo_title}"
    end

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
