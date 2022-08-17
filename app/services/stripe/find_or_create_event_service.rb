module Stripe
  class EventAlreadyProcessedError < StandardError; end

  class FindOrCreateEventService < ApplicationService
    attr_accessor :webhook_event, :account

    def initialize(webhook_event:, account:)
      self.webhook_event = webhook_event
      self.account = account
      super()
    end

    def call
      stripe_event = StripeEvent.find_by(
        stripe_event_id: webhook_event['id']
      )
      raise Stripe::EventAlreadyProcessedError, "event_id: #{webhook_event['id']}" if stripe_event

      StripeEvent.create!(
        account: account,
        stripe_event_id: webhook_event.id,
        data: webhook_event
      )
    end
  end
end
