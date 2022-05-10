class LmsRegistrationService < ApplicationService
  attr_accessor :user, :product_learning_items, :locale, :payment_transaction

  def initialize(
    user:,
    product_learning_items:,
    locale:,
    payment_transaction:
  )
    self.user = user
    self.product_learning_items = product_learning_items
    self.locale = locale
    self.payment_transaction = payment_transaction
  end

  def call
    LmsUserCreationService.call(
      user: user,
      products: product_learning_items,
      locale: locale
    )
    HandleProductsService.call(
      user: user,
      product_learning_items: product_learning_items,
      payment_transaction: payment_transaction
    )
  end
end
