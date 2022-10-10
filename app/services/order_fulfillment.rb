# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration

# TODO: should be completely rethought to handle product session and default product
class OrderFulfillment < ApplicationService
  attr_accessor :payment_transaction, :user

  def initialize(payment_transaction:, user:)
    self.payment_transaction = payment_transaction
    self.user = user
    super()
  end

  def call
    I18n.locale = user_locale

    create_invoice! if user.account.billing_detail.send_invoice_after_checkout

    ApplicationFeeRefundService.call(payment_transaction: payment_transaction) if discount_total
    # only organization_owner can buy
    user.organization_owner? ? create_organization_credits! : register_customer_to_learning_items!
  end

  private

  def discount_total
    @discount_total ||= stripe_checkout_session
                        .try(:[], 'total_details')
                        .try(:[], 'amount_discount')
  end

  def register_customer_to_learning_items!
    IndividualLearners::CreateAndRegisterCustomerToLearningItemsService.call(
      customer: user,
      products_learning_items: products_learning_items,
      locale: user_locale,
      payment_transaction: payment_transaction
    )
  end

  def create_organization_credits!
    Organizations::CreditsCreationService.call(
      organization_owner: user,
      products_learning_items: products_learning_items,
      locale: user_locale,
      payment_transaction: payment_transaction
    )
  end

  def create_invoice!
    InvoiceCreationJob.perform_later(
      user.account.stripe_account['id'],
      payment_transaction.id
    )
  end

  def products_learning_items
    @products_learning_items ||= JSON.parse(stripe_metadata['products']).map(&:with_indifferent_access)
  end

  def user_locale
    stripe_metadata['user_locale']
  end

  def stripe_metadata
    @stripe_metadata ||= @payment_transaction.stripe_checkout_session['metadata']
  end
end
