module Stripe
  class FindOrCreateEventService < ApplicationService
    attr_accessor :webhook_event

    def initialize(webhook_event)
      @webhook_event = webhook_event
    end

    def call
      @stripe_event = StripeEvent.find_by(
        stripe_event_id: webhook_event['id']
      )
      raise EventAlreadyProcessedError, "event_id: #{webhook_event['id']}" if @stripe_event.present?

      @stripe_event = StripeEvent.create!(
        account: account,
        stripe_event_id: webhook_event.id,
        data: webhook_event
      )
    end

    private

    def account
      @account ||= Account.find(webhook_event.metadata[:account_id])
    end
  end
end
