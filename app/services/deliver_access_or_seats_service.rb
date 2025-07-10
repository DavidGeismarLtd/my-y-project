class DeliverAccessOrSeatsService < ApplicationService
  attr_accessor :user, :account, :locale, :payment_transaction, :subscription, :registration_request, :products_learning_items, :rationale

  def initialize(user:, account:, locale:, products_learning_items:, payment_transaction: nil, subscription: nil, registration_request: nil, rationale: 'item_purchased')
    self.user = user
    self.account = account
    self.locale = locale
    self.products_learning_items = products_learning_items
    self.payment_transaction = payment_transaction
    self.subscription = subscription
    self.registration_request = registration_request
    self.rationale = rationale
  end

  def call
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
    Rails.logger.info("In DeliverAccessOrSeatsService#register_customer_to_learning_items")
    Rails.logger.info "Access History rationale: #{rationale}"
    IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
      learner: user,
      products_learning_items:,
      locale:,
      payment_transaction:,
      subscription:,
      registration_request:,
      rationale:
    )
  end
end