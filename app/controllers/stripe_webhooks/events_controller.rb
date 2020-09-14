class StripeWebhooks::EventsController < ApplicationController
  class UnexpectedEventTypeError < StandardError; end
  skip_before_action :verify_authenticity_token

  def create
    verify_signature(request) # Ensures that this is the Stripe Webhook that emited this event
    handle_event(event(payload, sig_header)) #

    render status: 200, json: {}

  rescue JSON::ParserError => e
    render status: 400, json: { error: 'Invalid payload' } and return
  rescue Stripe::SignatureVerificationError => e
    render status: 400, json: { error: 'Invalid signature' }  and return
  rescue UnexpectedEventTypeError => e
    render status: 200, json: {}  and return
  end

  private

  def handle_event event
    case event.type
    when 'payment_intent.succeeded'
      payment_intent = event.data.object # contains a Stripe::PaymentIntent
      puts 'PaymentIntent was successful!'
    when 'checkout.session.completed'
      checkout_session = event.data.object
      OrderFulfillment.perform(checkout_session)
      puts 'Checkout Session was completed!'
    else
      raise UnexpectedEventTypeError
    end
  end

  def verify_signature request
    event(payload, sig_header)
  end

  def event payload, sig_header
    @event ||= Stripe::Webhook.construct_event(
      payload, sig_header, ENV.fetch('STRIPE_WEBHOOK_SECRET')
    )
  end

  def payload
    @payload ||= request.body.read
  end

  def sig_header
    @sig_header ||= request.env['HTTP_STRIPE_SIGNATURE']
  end
end
