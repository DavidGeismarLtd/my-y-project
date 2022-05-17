class HandleProductsService < ApplicationService
  attr_accessor :product_learning_items, :user, :payment_transaction, :organization_credit

  # products {learning_item_global_id, product_id}
  def initialize(product_learning_items:, user:, payment_transaction:, organization_credit:)
    self.user = user
    self.product_learning_items = products
    self.payment_transaction = payment_transaction
    self.organization_credit = organization_credit
    super()
  end

  def call
    product_learning_items.each do |product_learning_item|
      register_user_to_learning_item!(product_learning_item)

      product = Product.find(product_learning_item[:product_id])
      next unless product.user_deactivation_period_in_days

      user.account.lms_client.update_user(
        user.learning_360_id,
        toDeactivateAt: deactivation_date(product)
      )
    end
  end

  private

  def register_user_to_learning_item!(product_learning_item)
    LmsItemRegistrationService.call(
      user: user,
      learning_item_global_id: product_learning_item[:learning_item_global_id],
      product_id: product_learning_item[:product_id],
      payment_transaction: payment_transaction,
      organization_credit: organization_credit
    )
  end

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
