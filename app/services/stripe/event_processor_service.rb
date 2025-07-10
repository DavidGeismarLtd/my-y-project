module Stripe
  class EventProcessorService < ApplicationService
    attr_accessor :request, :payload

    SUPPORTED_EVENTS = [
      'checkout.session.completed',
      'customer.subscription.deleted',
      'customer.subscription.created',
      'customer.subscription.updated',
      'invoice.paid',
      'customer.updated'
    ].freeze

    def initialize(request)
      @request = request
    end

    def call
      @payload = parse_payload
      return error_response('Invalid payload', 400) unless payload

      event_type = payload[:type]
      return error_response('Unsupported event type', 200) unless SUPPORTED_EVENTS.include?(event_type)

      process_based_on_event_type(event_type)
    rescue JSON::ParserError
      error_response('Invalid payload', 400)
    rescue Stripe::SignatureVerificationError
      error_response('Invalid signature', 400)
    rescue Stripe::UnexpectedEventTypeError
      error_response('Unhandled event type', 200)
    end

    private

    def parse_payload
      JSON.parse(request.body.read).with_indifferent_access
    end

    def process_based_on_event_type(event_type)
      case event_type
      when 'checkout.session.completed'
        CheckoutSessionCompletedService.call(payload)
      when 'customer.subscription.deleted'
        SubscriptionDeletedService.call(payload)
      when 'customer.subscription.created'
        SubscriptionCreatedService.call(payload)
      when 'customer.subscription.updated'
        SubscriptionUpdatedService.call(payload)
      when 'invoice.paid'
        InvoicePaidService.call(payload)
      when 'customer.updated'
        CustomerUpdatedService.call(payload)
      else
        error_response('Unhandled event type', 200)
      end
    end

    def error_response(message, status)
      OpenStruct.new(success?: false, error_message: message, error_status: status)
    end
  end
end
