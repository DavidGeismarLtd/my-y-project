class LmsRegistrationService < ApplicationService
  def initialize(
    user_id:,
    products:,
    locale:,
    payment_transaction_id:
  )
    @user_id = user_id
    @products = products
    @locale = locale
    @payment_transaction_id = payment_transaction_id
  end

  def call
    LmsUserCreationService.call(
      user_id: @user_id,
      products: @products,
      locale: @locale
    )
    HandleProductsService.call(
      user_id: @user_id,
      products: @products,
      payment_transaction_id: @payment_transaction_id
    )
  end
end
