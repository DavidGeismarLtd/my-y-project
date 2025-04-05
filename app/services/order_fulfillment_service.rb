# frozen_string_literal: true

# handles stripe "checkout.session.completed" event
# it handles multiple things :
# - sellsy client creation
# - sellsy invoice creation
# - 360 learning user creation
# - 360 learning user registration

# TODO: should be completely rethought to handle product session and default product
class OrderFulfillmentService < ApplicationService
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

    deliver_access_or_seats!

    OrderFulfillmentMailer.with(user:, payment_transaction:).new_order_fulfilled.deliver_later
  end

  private

  def deliver_access_or_seats!
    DeliverConsiderationForPaymentService.call(
      user:,
      account:,
      products_learning_items:,
      locale: user_locale,
      payment_transaction:,
      subscription:,
      registration_request: registration_request_from_metadata,
      rationale: 'item_purchased'
    )
  end

  def subscription
    # current_period_start is nil ?
    @subscription ||= if transaction_is_subscription?
                        Stripe::Subscriptions::CreateFromCheckoutSessionService.call(
                          user:,
                          account:,
                          checkout_session: payment_transaction.stripe_checkout_session,
                          stripe_event: payment_transaction.stripe_event,
                          payment_transaction:
                        )
                      end
  end

  def update_tax_number
    if user.organization_owner?
      user.organization.update(tax_number:)
    else
      user.update(tax_number:)
    end
  end

  def should_refund_application_fee?
    total_discount.positive? && application_fee_amount.positive?
  end

  def tax_number
    if account.payment_processor_stripe?
      @tax_number ||= payment_transaction.stripe_checkout_session['customer_details']['tax_ids']&.first.try(:[],
                                                                                                            'value')
    elsif account.payment_processor_paystack?
      @tax_number ||= nil
    end
  end

  def refund_partially_application_fee!
    ApplicationFeeRefundService.call(payment_transaction:)
  end

  def total_discount
    if account.payment_processor_stripe?
      payment_transaction
        .stripe_checkout_session
        .try(:[], 'total_details')
        .try(:[], 'amount_discount')
    elsif account.payment_processor_paystack?
      0
    end
  end

  def create_invoice!
    ::Yunoo::CreateInvoiceFromPaymentTransactionJob.perform_later(
      payment_transaction.id
    )
  end

  def products_learning_items
    @products_learning_items ||= if account.payment_processor_stripe?
                                   Stripe::ReconcileProductsLearningItemsService.call(
                                     products_from_metadata,
                                     payment_transaction.stripe_checkout_session['line_items']['data']
                                   )
                                 elsif account.payment_processor_paystack?
                                   products_from_metadata
                                 end
  end

  def user_locale
    payment_metadata['user_locale']
  end

  def products_from_metadata
    @products_from_metadata ||= JSON.parse(payment_metadata['products']).map(&:with_indifferent_access)
  end

  def registration_request_from_metadata
    return nil unless payment_metadata['registration_request_id'].present?
    registration_request_id = JSON.parse(payment_metadata['registration_request_id'])  
    @registration_request_from_metadata ||= RegistrationRequest.find(registration_request_id)
  end

  def application_fee_amount
    if account.payment_processor_stripe?
      payment_transaction.stripe_checkout_session['payment_intent']['application_fee_amount']
    elsif account.payment_processor_paystack?
      0
    end
  end

  def transaction_is_subscription?
    if account.payment_processor_stripe?
      payment_transaction.stripe_checkout_session['subscription'].present?
    elsif account.payment_processor_paystack?
      false
    end
  end

  def payment_metadata
    if account.payment_processor_stripe?
      @payment_metadata ||= @payment_transaction.stripe_checkout_session['metadata']
    elsif account.payment_processor_paystack?
      @payment_metadata ||= @payment_transaction.paystack_data['metadata']
    end
  end
end
