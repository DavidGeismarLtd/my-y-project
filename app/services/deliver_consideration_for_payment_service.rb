class DeliverConsiderationForPaymentService < ApplicationService
  attr_accessor :user, :account, :products_learning_items, :locale, :payment_transaction, :subscription, :registration_request, :rationale

  def initialize(user:, account:, products_learning_items:, locale:, payment_transaction:, subscription: nil, registration_request: nil, rationale: 'item_purchased')
    self.user = user
    self.account = account
    self.products_learning_items = products_learning_items
    self.locale = locale
    self.payment_transaction = payment_transaction
    self.subscription = subscription
    self.registration_request = registration_request
    self.rationale = rationale
  end

  def call
    # only organization_owner can buy
    if registration_request
      registration_request.update(status: "payment_completed")
    end
    Rails.logger.info("In DeliverConsiderationForPaymentService")
    Rails.logger.info "Registration rationale: #{rationale}"

    ::DeliverAccessOrSeatsService.call(
      user:,
      account:,
      locale:,
      products_learning_items:,
      payment_transaction:,
      subscription:,
      registration_request:,
      rationale:
    )
  end
end
