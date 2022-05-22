# frozen_string_literal: true

module StripeWebhooks
  # controller receiving stripe events from webhook
  class EventsController < ApplicationController
    include StripeSupport
    class UnexpectedEventTypeError < StandardError; end

    class EventAlreadyProcessedError < StandardError; end
    skip_before_action :verify_authenticity_token, raise: false
    skip_before_action :authenticate_user!, raise: false
    skip_before_action :set_locale, raise: false
    def create
      # Ensures that this is the Stripe Webhook that emited this event
      # necessary cause webhook is posting on main_app which is scoped to tenant
      ActsAsTenant.without_tenant do
        verify_signature(request)
        # only handle checkout.session.completed
        case current_event.type
        when 'checkout.session.completed'
          @user = handle_customer
          find_or_create_stripe_event
          Rails.logger.info 'Checkout Session was completed successfully!'
          # TO DO REACTIVATE
          current_shop.update_revenue(
            checkout_session.amount_total,
            payment_transaction_application_fee_amount
          )
          OrderFulfillment.call(
            payment_transaction: payment_transaction,
            user: @user
          )
          Rails.logger.info 'Order success'

        when 'customer.subscription.deleted'
          find_or_create_stripe_event
          if payload_object['object'] == 'subscription' && payload_object['canceled_at']
            RevokeRegistrationJob.perform_later(
              payload_object['id'],
              @stripe_event.id
            )
          end
        end

        @stripe_event.update(processed_at: Time.current) if @stripe_event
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

    def current_event
      @current_event ||= event(payload, sig_header)
    end

    def expanded_checkout_session
      @expanded_checkout_session ||= Stripe::Checkout::Session.retrieve({
                                                                          id: checkout_session.id,
                                                                          expand: ['line_items.data.price.product',
                                                                                   'customer', 'payment_intent', 'line_items.data.discounts']
                                                                        },
                                                                        { stripe_account: account.stripe_account['id'] })
    end

    def checkout_session
      @checkout_session ||= current_event.data.object
    end

    def find_or_create_stripe_event
      @stripe_event = StripeEvent.find_by(
        stripe_event_id: current_event['id']
      )
      raise EventAlreadyProcessedError, "event_id: #{current_event['id']}" if @stripe_event.present?

      @stripe_event = StripeEvent.create!(
        account: account,
        stripe_event_id: current_event.id,
        data: current_event
      )
    end

    def verify_signature(_request)
      event(payload, sig_header)
    end

    def event(payload, sig_header)
      current_event ||= Stripe::Webhook.construct_event(
        payload,
        sig_header,
        stripe_webhook_secret(payload)
      )
    end

    def stripe_webhook_secret(_payload)
      webhook_env_var = account.stripe_account_mode_live? ? 'STRIPE_WEBHOOK_LIVE_SECRET' : 'STRIPE_WEBHOOK_TEST_SECRET'
      ENV.fetch(webhook_env_var)
    end

    def account
      @account ||= customer.account
    end

    def customer
      @customer ||= Customer.find_by(stripe_id: payload_object['customer'])
    end

    def payload_object
      @payload_object ||= JSON.parse(payload)['data']['object']
    end

    def payload
      @payload ||= request.body.read
    end

    def sig_header
      @sig_header ||= request.env['HTTP_STRIPE_SIGNATURE']
    end

    def current_shop
      @current_shop ||= account.shop
    end

    def stripe_payment_intent
      @stripe_payment_intent ||= expanded_checkout_session.payment_intent
    end

    def payment_transaction
      @payment_transaction ||= PaymentTransaction.create!(
        account: account,
        user: @user,
        shop: current_shop,
        amount: payment_transaction_amount_total,
        application_fee_amount: payment_transaction_application_fee_amount,
        stripe_payment_intent: stripe_payment_intent,
        stripe_checkout_session: expanded_checkout_session,
        stripe_event: @stripe_event
      )
    end

    def payment_transaction_amount_total
      return stripe_payment_intent.amount if checkout_session.payment_intent

      checkout_session.amount_total
    end

    def payment_transaction_application_fee_amount
      return stripe_payment_intent.application_fee_amount if checkout_session.payment_intent

      0
    end

    def handle_customer
      c = Customer.find(checkout_session.metadata[:user_id])

      return c unless c.guest

      # the email is associated to an existing user
      # we should return this user !
      # if the guest user uses maliciously the email of a preexisting user
      # the registrations are not created on his account anyway !
      # however SSO wont work here
      preexisting_user = Customer.find_by_email(checkout_session[:customer_details][:email])
      return preexisting_user if preexisting_user

      # the guest has already bought a training using this browser (he has an lms_email)
      # we dont want to update his lms_email
      # the problem if two different person use the same browser to buy trainings
      # only the first will be created on 360Learning
      # + if you use someone else email on stripe
      return c if c.lms_email

      c.assign_attributes(
        lms_email: checkout_session[:customer_details][:email]
      )
      c.save(validate: false)
      c
    end
  end
end
