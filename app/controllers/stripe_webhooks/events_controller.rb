# frozen_string_literal: true

module StripeWebhooks
  # controller receiving stripe events from webhook
  class EventsController < ApplicationController
    SESSION_COMPLETED_EVENT_TYPE = 'checkout.session.completed'
    SUBSCRIPTION_DELETED_EVENT_TYPE = 'customer.subscription.deleted'
    SUPPORTED_EVENTS = [
      SESSION_COMPLETED_EVENT_TYPE,
      SUBSCRIPTION_DELETED_EVENT_TYPE
    ].freeze
    class UnexpectedEventTypeError < StandardError; end

    class EventAlreadyProcessedError < StandardError; end

    skip_before_action :verify_authenticity_token, raise: false
    skip_before_action :authenticate_user!, raise: false
    skip_before_action :set_locale, raise: false

    def create
      return render status: 200, json: {} unless SUPPORTED_EVENTS.include?(payload[:type])

      ActiveRecord::Base.transaction do
        handle_event!
      end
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

    def handle_event!
      # necessary cause webhook is posting on main_app which is scoped to tenant
      ActsAsTenant.without_tenant do
        find_or_create_stripe_event!
        case current_event.type
        when SESSION_COMPLETED_EVENT_TYPE
          handle_checkout_session_completed
        when SUBSCRIPTION_DELETED_EVENT_TYPE
          handle_subscription_deleted
        end

        @stripe_event.update(processed_at: Time.current)
      end
    end

    def handle_subscription_deleted
      if payload_object[:object] == 'subscription' && payload_object[:canceled_at]
        RevokeRegistrationJob.perform_later(
          payload_object[:id],
          @stripe_event.id
        )
      end
    end

    def handle_checkout_session_completed
      Stripe::CheckoutSessionCompletedService.call(
        checkout_session: current_event.data.object,
        stripe_event: @stripe_event,
        account: account
      )
    end

    def find_or_create_stripe_event!
      @stripe_event ||= Stripe::FindOrCreateEventService.call(
        webhook_event: current_event,
        account: account
      )
    end

    def account
      @account ||= Account.find(payload_object[:metadata][:account_id])
    end

    def current_event
      # Ensures that this is the Stripe Webhook that emited this event
      @current_event = Stripe::ConstructEventService.call(
        request: request,
        account: account
      )
    end

    def payload_object
      @payload_object ||= payload[:data][:object]
    end

    def payload
      @payload ||= JSON.parse(request.body.read).with_indifferent_access
    end
  end
end
