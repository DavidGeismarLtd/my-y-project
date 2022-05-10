class RegisterCollaboratorsService < ApplicationService
  def initialize(collaborator_ids, product_id, learning_item_global_id)
    @collaborator_ids = collaborator_id
    @product_id = product_id
    @learning_item_global_id = learning_item_global_id
    @product_learning_items = [{
      product_id: product_id,
      learning_item_global_id: learning_item_global_id
    }]
  end

  def call
    learning_item = GlobalID::Locator.find(@learning_item_global_id)
    product = Product.find(product_id)
    @collaborator_ids.each do |collaborator_id|
      credit = BusinessManagersLearningItemCredit.find_by(
        status: 'valid',
        learning_item_id: learning_item.id,
        learning_item_type: learning_item.class.to_s
      )
      if credit
        LmsUserCreationService.call(
          user_id: collaborator_id,
          product_learning_items: @product_learning_items ,
          locale: 'fr'
        )
        HandleProductsService.call(
          user_id: collaborator_id,
          products: @product_learning_items,
          payment_transaction_id: @payment_transaction_id
        )
      else
        raise UnsufficientCreditError.new(
          message: "You don't have credit for #{learning_item.}"
        )
      end
    end
  end
end
