# frozen_string_literal: true

module Stripe
  class UnexpectedEventTypeError < StandardError; end
end

module StripeWebhooks
  # controller receiving stripe events from webhook
  class EventsController < ApplicationController
    SESSION_COMPLETED_EVENT_TYPE = 'checkout.session.completed'
    SUBSCRIPTION_DELETED_EVENT_TYPE = 'customer.subscription.deleted'
    SUPPORTED_EVENTS = [
      SESSION_COMPLETED_EVENT_TYPE,
      SUBSCRIPTION_DELETED_EVENT_TYPE
    ].freeze
    skip_before_action :set_global_editables, raise: false
    skip_before_action :set_datalayer_actions, raise: false
    skip_before_action :verify_authenticity_token, raise: false
    skip_before_action :authenticate_user!, raise: false
    skip_before_action :set_locale, raise: false
    skip_before_action :redirect_to_maintenance_path_if_maintenance_mode?, raise: false
    skip_before_action :set_current_tenant_by_subdomain_and_domain, raise: false

    def create
      return render status: 200, json: {} unless SUPPORTED_EVENTS.include?(payload[:type])

      return render status: 200, json: { info: 'event_already_processed' } if stripe_event_exists?

      handle_event!
      render status: 200, json: {}
      # rescue JSON::ParserError
      #   render status: 400, json: { error: 'Invalid payload' } and return
      # rescue Stripe::SignatureVerificationError
      #   render status: 400, json: { error: 'Invalid signature' } and return
      # rescue Stripe::UnexpectedEventTypeError
      #   render status: 200, json: {} and return
    end

    private

    def stripe_event_exists?
      ActsAsTenant.without_tenant do
        StripeEvent.find_by(stripe_event_id: current_event['id'])
      end
    end

    def handle_event!
      # necessary cause webhook is posting on main_app which is scoped to tenant
      ActsAsTenant.without_tenant do
        case current_event.type
        when SESSION_COMPLETED_EVENT_TYPE
          handle_checkout_session_completed
        when SUBSCRIPTION_DELETED_EVENT_TYPE
          handle_subscription_deleted
        end

        stripe_event.update(processed_at: Time.current)
      end
    end

    def handle_subscription_deleted
      return unless payload_object[:object] == 'subscription' && payload_object[:canceled_at]

      RevokeRegistrationJob.perform_later(
        payload_object[:id],
        stripe_event.id
      )
    end

    def handle_checkout_session_completed
      Stripe::CheckoutSessionCompletedService.call(
        checkout_session: current_event.data.object,
        stripe_event:,
        account:
      )
    end

    def stripe_event
      @stripe_event ||= StripeEvent.create!(
        account:,
        stripe_event_id: current_event.id,
        data: current_event
      )
    end

    def account
      @account ||= Account.find(payload_object[:metadata][:account_id])
    end

    def current_event
      # Ensures that this is the Stripe Webhook that emited this event
      @current_event = Stripe::ConstructEventService.call(
        request:,
        account:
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
