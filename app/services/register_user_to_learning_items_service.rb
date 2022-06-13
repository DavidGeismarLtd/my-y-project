class RegisterUserToLearningItemsService < ApplicationService
  # products {learning_item_global_id, product_id}
  def initialize(product_learning_items:, user_id:, payment_transaction_id: nil, organization_id: false)
    @user_id = user_id
    @product_learning_items = product_learning_items
    @payment_transaction_id = payment_transaction_id
    @organization_id = organization_id
  end

  def call
    @product_learning_items.each do |product_learning_item|
      product = Product.find(product_learning_item[:product_id])
      LmsItemRegistrationService.call(
        user_id: user.id,
        learning_item_global_id: product_learning_item[:learning_item_global_id],
        product_id: product_learning_item[:product_id],
        payment_transaction_id: @payment_transaction_id,
        organization_credit_id: fetch_valid_credit(
          product_learning_item[:product_id],
          product_learning_item[:learning_item_global_id]
        )
      )
      next unless product.user_deactivation_period_in_days

      user.account.lms_client.update_user(
        user.learning_360_id,
        toDeactivateAt: deactivation_date(product)
      )
    end
  end

  private

  def fetch_valid_credit(product_id, learning_item_id)
    Organizations::FetchValidCreditService.call(
      product_id: product_id,
      learning_item_id: learning_item_id,
      organization_id: @organization_id,
      user_id: @user_id
    )
  end

  def user
    @user ||= User.find(@user_id)
  end

  def deactivation_date(product)
    (Date.today + product.user_deactivation_period_in_days.days).strftime('%Y-%m-%d')
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
