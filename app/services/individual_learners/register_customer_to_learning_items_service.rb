module IndividualLearners
  class RegisterCustomerToLearningItemsService < ApplicationService
    # products {learning_item_global_id, product_id}
    def initialize(product_learning_items:, customer_id:, payment_transaction_id:)
      @customer_id = customer_id
      @product_learning_items = product_learning_items
      @payment_transaction_id = payment_transaction_id
    end

    def call
      @product_learning_items.each do |product_learning_item|
        product = Product.find(product_learning_item[:product_id])
        RegisterCustomerToLearningItemService.call(
          customer_id: customer.id,
          learning_item_global_id: product_learning_item[:learning_item_global_id],
          product_id: product_learning_item[:product_id],
          payment_transaction_id: @payment_transaction_id
        )
        next unless product.user_deactivation_period_in_days

        customer.account.lms_client.update_user(
          customer.learning_360_id,
          toDeactivateAt: deactivation_date(product)
        )
      end
    end

    private

    def customer
      @customer ||= Customer.find(@customer_id)
    end

    def deactivation_date(product)
      (Date.today + product.user_deactivation_period_in_days.days).strftime('%Y-%m-%d')
    end
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
