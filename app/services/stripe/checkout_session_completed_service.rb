class CheckoutSessionCompletedService < ApplicationService
  include StripeEventsSupport
  attr_reader :webhook_event, :stripe_account_id

  def initialize(webhook_event, stripe_account_id)
    @webhook_event = webhook_event
    @stripe_account_id = stripe_account_id
  end

  def call
    Stripe::FindOrCreateEventService.call(webhook_event)
    UpdateShopRevenueService.call(checkout_session)
    OrderFulfillment.call(
      payment_transaction: payment_transaction,
      user: customer
    )
    Rails.logger.info 'CheckoutSessionCompletedService success'
  end

  private

  def checkout_session
    @checkout_session ||= Stripe::Checkout::Session.retrieve({
                                                               id: webhook_event.id,
                                                               expand: ['line_items.data.price.product',
                                                                        'customer', 'payment_intent', 'line_items.data.discounts']
                                                             },
                                                             { stripe_account: stripe_account_id })
  end
end
