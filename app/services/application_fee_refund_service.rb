class ApplicationFeeRefundService < ApplicationService
  class UndefinedApplicationFeeIdError < StandardError; end

  class NegativeRefundApplicationFeeAmountErrror < StandardError; end

  include StripeSupport
  attr_accessor :payment_transaction

  def initialize(payment_transaction:)
    self.payment_transaction = payment_transaction
    super()
  end

  def call
    partial_refund_application_fee!
  rescue UndefinedApplicationFeeIdError, NegativeRefundApplicationFeeAmountErrror, Stripe::InvalidRequestError => e
    Sentry.capture_exception(e)
  end

  private

  def partial_refund_application_fee!
    ApplicationFeeRefund.create!(
      stripe_data: stripe_application_fee_refund,
      payment_transaction: payment_transaction
    )
  end

  def stripe_application_fee_refund
    @stripe_application_fee_refund ||= Stripe::ApplicationFee.create_refund(
      stripe_application_fee_id,
      stripe_application_fee_refund_params,
      stripe_connected_account_header
    )
  end

  def stripe_connected_account_header
    {
      api_key: stripe_platform_secret_key(account, payment_mode)
    }
  end

  def payment_mode
    @payment_mode ||= payment_transaction.stripe_checkout_session['id'].starts_with?('cs_test') ? 'test' : 'live'
  end

  def stripe_application_fee_refund_params
    {
      amount: stripe_partial_refund_application_fee_amount
    }
  end

  # 675 - 555 = 120
  def stripe_partial_refund_application_fee_amount
    @stripe_partial_refund_application_fee_amount ||= stripe_perceived_application_fee_amount - actual_application_fee

    return @stripe_partial_refund_application_fee_amount if @stripe_partial_refund_application_fee_amount.positive?

    raise NegativeRefundApplicationFeeAmountErrror, negative_refund_application_fee_amount_error_message
  end

  #  6000 * 10/100 +75 = 675
  def stripe_perceived_application_fee_amount
    @stripe_perceived_application_fee_amount ||= stripe_charge_data['application_fee_amount']
  end

  # 4800 * 10/100 + 75 = 555
  def actual_application_fee
    @actual_application_fee = ApplicationFeeCalculator.call(
      account.shop,
      actual_subtotal_charged_with_discount
    )
  end

  #   6000 - 1200 4800
  def actual_subtotal_charged_with_discount
    transaction_subtotal - total_discount
  end

  def account
    @account ||= payment_transaction.account
  end

  def transaction_subtotal
    @transaction_subtotal ||= payment_transaction.stripe_checkout_session['amount_subtotal']
  end

  def total_discount
    @total_discount ||= payment_transaction
                        .stripe_checkout_session['total_details']['amount_discount']
  end

  def stripe_charge_data
    @stripe_charge_data ||= payment_transaction.stripe_payment_intent['charges']['data'].first
  end

  def payment_intent_id
    @payment_intent_id ||= payment_transaction.stripe_payment_intent['id']
  end

  def stripe_application_fee_id
    return @stripe_application_fee_id if @stripe_application_fee_id

    @stripe_application_fee_id ||= stripe_charge_data['application_fee']

    return @stripe_application_fee_id unless @stripe_application_fee_id.blank?

    raise UndefinedApplicationFeeIdError, undefined_application_fee_error_message
  end

  def negative_refund_application_fee_amount_error_message
    "A negative amount for refund application fee has been computed #{@stripe_partial_refund_application_fee_amount}, please check what is going on"
  end

  def undefined_application_fee_error_message
    "Stripe fails to provide application_fee_id for payment intent #{payment_intent_id}, cannot perform partial refund"
  end
end
