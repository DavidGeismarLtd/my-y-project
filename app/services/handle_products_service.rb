class HandleProductsService < ApplicationService
  # products {learning_item_global_id, product_id}
  def initialize(products:, user_id:, payment_transaction_id:)
    @user = User.find(user_id)
    @products = products
    @payment_transaction_id = payment_transaction_id
  end

  def call
    @products.each do |product_learning_item|
      LmsItemRegistrationService.perform(
        user_id: @user.id,
        learning_item_global_id: product_learning_item[:learning_item_global_id],
        product_id: product_learning_item[:product_id],
        payment_transaction_id: @payment_transaction_id
      )
      product = Product.find(product_learning_item[:product_id])
      next unless product.user_deactivation_period_in_days

      @user.account.lms_client.update_user(
        @user.learning_360_id,
        toDeactivateAt: deactivation_date(product)
      )
    end
  end

  private

  # def accessible_learning_item
  # end

  def deactivation_date(product)
    (Date.today + product.user_deactivation_period_in_days.days).strftime('%Y-%m-%d')
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
