# class BusinessManagerLearningItemsCreationService < ApplicationService
#   def initialize(
#     business_manager_id:,
#     products_learning_items:,
#     locale:,
#     payment_transaction_id:
#   )
#     @business_manager = BusinessManager.find(user_id)
#     @products_learning_items = products_learning_items
#     @locale = locale
#     @payment_transaction_id = payment_transaction_id
#   end
#
#   def call
#     @products_learning_items.each do |product_learning_item|
#       BusinessManagerLearningItem.create(
#         learning_item: GlobalID::Locator.locate product_learning_item[:learning_item_global_id],
#         user: @business_manager,
#         quantity: product_learning_item[:quantity]
#       )
#       LmsItemRegistrationService.call(
#         user_id: @user.id,
#         learning_item_global_id: product_learning_item[:learning_item_global_id],
#         product_id: product_learning_item[:product_id],
#         payment_transaction_id: @payment_transaction_id
#       )
#       product = Product.find(product_learning_item[:product_id])
#       next unless product.user_deactivation_period_in_days
#
#       @user.account.lms_client.update_user(
#         @user.learning_360_id,
#         toDeactivateAt: deactivation_date(product)
#       )
#     end
#   end
# end
