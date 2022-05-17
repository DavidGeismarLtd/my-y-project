class RegisterCollaboratorToLearningItemService < ApplicationService
  def initialize(organization_id:, collaborator_id:, product_id:, learning_item_global_id:, locale: 'fr')
    @organization_id = organization_id
    @collaborator_id = collaborator_id
    @product_id = product_id
    @learning_item_global_id = learning_item_global_id
    @product_learning_item = [{
      learning_item_global_id: learning_item_global_id,
      product_id: product_id
    }]
  end

  def call
    binding.pry
    if product.stripe_checkout_mode_free? || credit
      LmsUserCreationService.call(
        user_id: @collaborator_id,
        groups: groups,
        locale: @locale
      )
      HandleProductsService.call(
        user_id: @collaborator_id,
        product_learning_items: @product_learning_item,
        payment_transaction_id: @payment_transaction_id,
        organization_credit_id: product.stripe_checkout_mode_free? ? nil : credit.id
      )
    else
      raise Exceptions::InsufficientCreditErrorForOperation.new(
        unsufficient_credit_error_message(collaborator),
        collaborator,
        learning_item
      )
    end
  end

  private

  def credit
    @credit ||= OrganizationCredit.find_by(
      status: 'valid',
      learning_item_id: learning_item.is_a?(Session) ? learning_item.program.id : learning_item.id,
      learning_item_type: learning_item.is_a?(Session) ? 'Program' : learning_item.class.to_s
    )
  end

  def groups
    @groups ||= FindGroupAutomationsService.call(learning_item_global_ids: [@learning_item_global_id])
  end

  def collaborator
    @collaborator ||= Collaborator.find(@collaborator_id)
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(@learning_item_global_id)
  end

  def product
    @product ||= Product.find(@product_id)
  end

  def unsufficient_credit_error_message(collaborator)
    if learning_item.is_a?(Session)
      return "Insufficient credits to register #{collaborator.full_name} to #{product.yunoo_title} (#{learning_item.startDate} - #{learning_item.endDate})"
    end

    "Insufficient credits to register #{collaborator.full_name} to #{product.yunoo_title}"
  end
end
