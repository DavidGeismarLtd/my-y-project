# frozen_string_literal: true

module Stripe
  class UnexpectedEventTypeError < StandardError; end
end

module StripeWebhooks
  # controller receiving stripe events from webhook
  class EventsController < ApplicationController
    SESSION_COMPLETED_EVENT_TYPE = 'checkout.session.completed'
    SUBSCRIPTION_DELETED_EVENT_TYPE = 'customer.subscription.deleted'
    SUBSCRIPTION_CREATED_EVENT_TYPE = 'customer.subscription.created'
    SUBSCRIPTION_UPDATED_EVENT_TYPE = 'customer.subscription.updated'
    SUBSCRIPTION_RESUMED_EVENT_TYPE = 'customer.subscription.resumed'
    SUBSCRIPTION_PAUSED_EVENT_TYPE = 'customer.subscription.paused'
    INVOICE_PAID_EVENT_TYPE = 'invoice.paid'
    SUPPORTED_EVENTS = [
      SESSION_COMPLETED_EVENT_TYPE,
      SUBSCRIPTION_DELETED_EVENT_TYPE,
      INVOICE_PAID_EVENT_TYPE,
      SUBSCRIPTION_CREATED_EVENT_TYPE,
      SUBSCRIPTION_UPDATED_EVENT_TYPE,
      SUBSCRIPTION_RESUMED_EVENT_TYPE,
      SUBSCRIPTION_PAUSED_EVENT_TYPE
    ].freeze
    skip_before_action :set_global_editables, raise: false
    skip_before_action :set_datalayer_actions, raise: false
    skip_before_action :verify_authenticity_token, raise: false
    skip_before_action :authenticate_user!, raise: false
    skip_before_action :set_locale, raise: false
    skip_before_action :redirect_to_maintenance_path_if_maintenance_mode?, raise: false
    skip_before_action :set_current_tenant_by_subdomain_and_domain, raise: false

    def create
      return render status: 200, json: { info: 'unsupported_event' } unless SUPPORTED_EVENTS.include?(payload[:type])

      return render status: 200, json: { info: 'event_already_processed' } if stripe_event_exists?

      handle_event!
      render status: 200, json: {}
    rescue JSON::ParserError
      render status: 400, json: { error: 'Invalid payload' } and return
    rescue Stripe::SignatureVerificationError
      render status: 400, json: { error: 'Invalid signature' } and return
    rescue Stripe::UnexpectedEventTypeError
      render status: 200, json: {} and return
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
        when SUBSCRIPTION_CREATED_EVENT_TYPE
          # This event type we might not need to handle because
          # we already open access with session_completed
          handle_subscription_created
        when INVOICE_PAID_EVENT_TYPE
          handle_paid_invoice
        when SUBSCRIPTION_UPDATED_EVENT_TYPE
          handle_subscription_updated
        when SUBSCRIPTION_PAUSED_EVENT_TYPE
          handle_subscription_paused
        when SUBSCRIPTION_RESUMED_EVENT_TYPE
          handle_subscription_resumed
        end

        stripe_event.update(processed_at: Time.current)
      end
    end

    def handle_subscription_created
      # maybe create a subscription here to store the object from stripe
      # link it to the right registration
      # find the registration by stripe_subscription_id
      registration = Registration.find_by(stripe_subscription_id: payload_object[:id])
      registration.update(stripe_subscription_status: payload_object[:status])
      stripe_event.update(registration_id: registration.id)
      # update stripe event with registraiton id
      # update registration with current subscription status
    end

    def handle_subscription_paused
      binding.pry
      registration = Registration.find_by(stripe_subscription_id: payload_object[:id])
      registration.update(stripe_subscription_status: payload_object[:status])
      stripe_event.update(registration_id: registration.id)
      registration.revoke_access!
    end

    def handle_subscription_resumed
      registration = Registration.find_by(stripe_subscription_id: payload_object[:id])
      registration.update(stripe_subscription_status: payload_object[:status])
      stripe_event.update(registration_id: registration.id)
      registration.revoke_access!
    end

    def handle_paid_invoice
      binding.pry
    end

    def handle_subscription_updated
      return unless payload_object[:object] == 'subscription'

      binding.pry

      if payload_object[:canceled_at]
        RevokeRegistrationJob.perform(
          payload_object[:id],
          stripe_event.id
        )
      else
        ReactivateSubscriptionService.call
      end
    end

    def handle_subscription_deleted
      binding.pry
      return unless payload_object[:object] == 'subscription' && payload_object[:canceled_at]

      RevokeRegistrationJob.perform_later(
        payload_object[:id],
        stripe_event.id
      )
    end

    def handle_checkout_session_completed
      binding.pry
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
      @account ||= Account.find(account_id)
    end

    def account_id
      return payload_object[:metadata][:account_id] if payload_object[:metadata][:account_id]

      return unless payload[:data][:object][:customer]

      Customer.where('stripe_live_id = ? OR stripe_test_id = ?', payload[:data][:object][:customer],
                     payload[:data][:object][:customer]).first.account_id
    end

    def current_event
      # Ensures that this is the Stripe Webhook that emited this event
      @current_event = Stripe::ConstructEventService.call(
        request:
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
