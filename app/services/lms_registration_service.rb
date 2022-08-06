class LmsRegistrationService < ApplicationService
  attr_accessor :user, :products, :locale, :payment_transaction

  def initialize(
    user:,
    products:,
    locale:,
    payment_transaction:
  )
    self.user = user
    self.products = products
    self.locale = locale
    self.payment_transaction = payment_transaction
  end

  def call
    LmsUserCreationService.call(
      user: user,
      products: products,
      locale: locale
    )
    HandleProductsService.call(
      user: user,
      products: products,
      payment_transaction: payment_transaction
    )
  end
end
