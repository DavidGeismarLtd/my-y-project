module IndividualLearners
  # product_learning_items = { product_id:, learning_item_id:}
  class CreateAndRegisterCustomerToLearningItemsService < ApplicationService
    def initialize(
      customer_id:,
      product_learning_items:,
      locale:,
      payment_transaction_id:
    )
      @customer_id = customer_id
      @product_learning_items = product_learning_items
      @locale = locale
      @payment_transaction_id = payment_transaction_id
    end

    def call
      LmsUserCreationService.call(
        user_id: @customer_id,
        group_ids: group_ids,
        locale: @locale
      )
      RegisterCustomerToLearningItemsService.call(
        customer_id: @customer_id,
        product_learning_items: @product_learning_items,
        payment_transaction_id: @payment_transaction_id
      )
    end

    private

    def group_ids
      @group_ids ||= FindGroupIdsAutomationsService.call(learning_item_global_ids: learning_item_global_ids)
    end

    def learning_item_global_ids
      @product_learning_items.pluck(:learning_item_global_id)
    end
  end
end
