# frozen_string_literal: true

module StripeWebhooks
  # controller receiving stripe events from webhook
  class EventsController < ApplicationController
    class UnexpectedEventTypeError < StandardError; end

    class EventAlreadyProcessedError < StandardError; end
    skip_before_action :verify_authenticity_token
    skip_before_action :authenticate_user!

    def create
      verify_signature(request) # Ensures that this is the Stripe Webhook that emited this event
      handle_event(event(payload, sig_header)) #

      render status: 200, json: {}
    rescue JSON::ParserError
      render status: 400, json: { error: 'Invalid payload' } and return
    rescue Stripe::SignatureVerificationError
      render status: 400, json: { error: 'Invalid signature' } and return
    rescue UnexpectedEventTypeError
      render status: 200, json: {} and return
    rescue EventAlreadyProcessedError => e
      Sentry.capture_exception(e)
      render status: 200, json: {} and return
    end

    private

    def handle_event(event)
      stripe_event = StripeEvent.find_by(
        stripe_event_id: event['id']
      )
      raise EventAlreadyProcessedError, "event_id: #{event['id']}" if stripe_event.present?

      stripe_event = StripeEvent.create(
        stripe_event_id: event['id'],
        data: event
      )

      case event.type

      # when 'charge.suceeded'
      #   user = User.find(checkout_session.metadata[:user_id])
      #   account = user.account
      #   TODO this should be done here but for some reason metadata is not provided
      #   ApplicationFeeCalculator.call()
      when 'payment_intent.succeeded'
        payment_intent = event.data.object # contains a Stripe::PaymentIntent
        Rails.logger.info 'PaymentIntent was successful!'
      when 'checkout.session.completed'
        checkout_session = event.data.object
        Rails.logger.info 'Checkout Session was completed successfully!'
        OrderFulfillment.perform(
          checkout_session,
          stripe_event
        )
        Rails.logger.info 'Order success'
      else
        raise UnexpectedEventTypeError
      end

      stripe_event.update(processed_at: Time.current)
    end

    def verify_signature(_request)
      event(payload, sig_header)
    end

    def event(payload, sig_header)
      @event ||= Stripe::Webhook.construct_event(
        payload,
        sig_header,
        ENV.fetch('STRIPE_WEBHOOK_SECRET')
      )
    end

    def payload
      @payload ||= request.body.read
    end

    def sig_header
      @sig_header ||= request.env['HTTP_STRIPE_SIGNATURE']
    end
  end
end
