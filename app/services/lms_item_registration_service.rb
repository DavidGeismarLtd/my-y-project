# frozen_string_literal: true

# Post successfull checkout
# user is created on 360Learning
# user is added to sessions and groups and 360Learning
class LmsItemRegistrationService
  def initialize(user_id:, learning_item_global_id:, product_id:, payment_transaction_id:)
    @user = User.find(user_id)
    @payment_transaction = PaymentTransaction.find(payment_transaction_id)
    @product = Product.find(product_id)
    @learning_item = GlobalID::Locator.locate learning_item_global_id
  end

  def perform
    Registration.create_with_360(
      account: @user.account,
      user: @user,
      learning_item: @learning_item,
      product: @product,
      payment_transaction: @payment_transaction
    )
  end

  private

  def find_all_group_automations
    groups = []
    @sessions.each do |session|
      groups << session.all_group_automations
    end
    groups.flatten.uniq
  end

  def create_registrations
    @sessions.each do |session|
      Registration.create_with_360(
        account: @user.account,
        user: @user,
        session: session,
        payment_transaction: @payment_transaction
      )
    end
  end
end
