class ApplicationFeeRefundService < ApplicationService
  attr_accessor :payment_transaction

  def initialize(payment_transaction)
    self.payment_transaction = payment_transaction
    super()
  end

  def call
    partial_refund_application_fee!
  end

  private

  def partial_refund_application_fee!
    Stripe::ApplicationFee.create_refund(
      stripe_application_fee_id,
      {
        amount: stripe_partial_refund_application_fee_amount
      }
    )
  end

  def stripe_partial_refund_application_fee_amount
    @stripe_partial_refund_application_fee_amount ||= perceived_application_fee_amount - stripe_application_fee_amount
  end

  def stripe_application_fee_amount
    @actual_application_fee = ApplicationFeeCalculator.call(
      user.account.shop,
      actual_amount_charged_with_discount
    )
  end

  def actual_amount_charged_with_discount
    payment_transaction.stripe_checkout_session['amount_total']
  end

  def discount_total
    @discount_total ||= payment_transaction.stripe_checkout_session
                                           .try(:[], 'total_details')
                                           .try(:[], 'amount_discount')
  end

  def stripe_charge_data
    @stripe_charge_data ||= payment_transasction.stripe_payment_intent['charges']['data'].first
  end

  def stripe_application_fee_id
    @stripe_application_fee_id ||= @stripe_charge_data['application_fee']
  end

  def stripe_perceived_application_fee_amount
    @stripe_perceived_application_fee_amount ||= @stripe_charge_data['application_fee_amount']
  end
end
