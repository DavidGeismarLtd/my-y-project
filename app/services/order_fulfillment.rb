# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration

# TODO: should be completely rethought to handle product session and default product
class OrderFulfillment < ApplicationService
  attr_accessor :payment_transaction, :user, :account

  def initialize(payment_transaction:, user:)
    self.payment_transaction = payment_transaction
    self.user = user
    self.account = user.account
    super()
  end

  def call
    I18n.locale = user_locale

    update_tax_number if tax_number.present?

    create_invoice! if account.yunoo_invoicing_active?

    refund_partially_application_fee! if should_refund_application_fee?

    create_subscription if payment_transaction.stripe_checkout_session['subscription']
    # only organization_owner can buy
    if user.organization_owner?
      create_organization_credits!
    elsif account.has_lms?
      register_customer_to_learning_items!
    end
    OrderFulfillmentMailer.with(user:, payment_transaction:).new_order_fulfilled.deliver_later
  end

  private

  def create_subscription
    # current_period_start is nil ?
    @subscription = Subscription.create!(
      user:,
      account:,
      stripe_id: payment_transaction.stripe_checkout_session['subscription']['id'],
      stripe_data: payment_transaction.stripe_checkout_session['subscription'],
      current_period_start: Time.at(payment_transaction.stripe_checkout_session['subscription']['current_period_start']),
      current_period_end: Time.at(payment_transaction.stripe_checkout_session['subscription']['current_period_end']),
      status: payment_transaction.stripe_checkout_session['subscription']['status'],
      start_date: Time.at(payment_transaction.stripe_checkout_session['subscription']['start_date']),
      payment_transaction:
    )
    payment_transaction.stripe_event.update(subscription: @subscription)
  end

  def update_tax_number
    if user.organization_owner?
      user.organization.update(tax_number:)
    else
      user.update(tax_number:)
    end
  end

  def should_refund_application_fee?
    total_discount.positive? && payment_transaction.stripe_checkout_session['payment_intent']['application_fee_amount'].positive?
  end

  def tax_number
    @tax_number ||= payment_transaction.stripe_checkout_session['customer_details']['tax_ids']&.first.try(:[], 'value')
  end

  def refund_partially_application_fee!
    ApplicationFeeRefundService.call(payment_transaction:)
  end

  def total_discount
    payment_transaction
      .stripe_checkout_session
      .try(:[], 'total_details')
      .try(:[], 'amount_discount')
  end

  def register_customer_to_learning_items!
    IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
      learner: user,
      products_learning_items:,
      locale: user_locale,
      payment_transaction:,
      subscription: @subscription
    )
  end

  def create_organization_credits!
    Organizations::CreditsCreationService.call(
      organization_owner: user,
      products_learning_items:,
      locale: user_locale,
      payment_transaction:,
      subscription: @subscription
    )
  end

  def create_invoice!
    ::Yunoo::CreateInvoiceFromPaymentTransactionJob.perform_later(
      payment_transaction.id
    )
  end

  def products_learning_items
    @products_learning_items ||= Stripe::ReconcileProductsLearningItemsService.call(
      JSON.parse(stripe_metadata['products']).map(&:with_indifferent_access),
      payment_transaction.stripe_checkout_session['line_items']['data']
    )
  end

  def user_locale
    stripe_metadata['user_locale']
  end

  def stripe_metadata
    @stripe_metadata ||= @payment_transaction.stripe_checkout_session['metadata']
  end
end
