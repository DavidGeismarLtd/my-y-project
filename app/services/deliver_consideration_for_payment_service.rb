class DeliverConsiderationForPaymentService < ApplicationService
  attr_accessor :user, :account, :products_learning_items, :locale, :payment_transaction, :subscription, :registration_request

  def initialize(user:, account:, products_learning_items:, locale:, payment_transaction:, subscription: nil, registration_request: nil)
    self.user = user
    self.account = account
    self.products_learning_items = products_learning_items
    self.locale = locale
    self.payment_transaction = payment_transaction
    self.subscription = subscription
    self.registration_request = registration_request
  end

  def call
    # only organization_owner can buy
    if registration_request
      registration_request.update(status: "payment_completed")
    end
    if user.organization_owner?
      create_organization_credits!
    elsif account.has_lms?
      register_customer_to_learning_items!
    end
  end

  private

  def create_organization_credits!
    Organizations::CreditsCreationService.call(
      organization_owner: user,
      products_learning_items:,
      locale:,
      payment_transaction:,
      subscription:,
      registration_request:
    )
  end

  def register_customer_to_learning_items!
    IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
      learner: user,
      products_learning_items:,
      locale:,
      payment_transaction:,
      subscription:,
      registration_request:
    )
  end
end
