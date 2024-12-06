# frozen_string_literal: true

module Stripe
  class UnexpectedEventTypeError < StandardError; end
end

module StripeWebhooks
  # controller receiving stripe events from webhoo
  # Order in which events are received:
  # 1. checkout.session.completed
  # 2. customer.subscription.created
  # 3. invoice.paid
  # 4. customer.subscription.updated

  class EventsController < ApplicationController
    SESSION_COMPLETED_EVENT_TYPE = 'checkout.session.completed'
    SUBSCRIPTION_DELETED_EVENT_TYPE = 'customer.subscription.deleted'
    SUBSCRIPTION_CREATED_EVENT_TYPE = 'customer.subscription.created'
    SUBSCRIPTION_UPDATED_EVENT_TYPE = 'customer.subscription.updated'
    SUBSCRIPTION_RESUMED_EVENT_TYPE = 'customer.subscription.resumed'
    SUBSCRIPTION_PAUSED_EVENT_TYPE = 'customer.subscription.paused'
    CUSTOMER_UPDATED_EVENT_TYPE = 'customer.updated'
    INVOICE_PAID_EVENT_TYPE = 'invoice.paid'
    SUPPORTED_EVENTS = [
      SESSION_COMPLETED_EVENT_TYPE,
      SUBSCRIPTION_DELETED_EVENT_TYPE,
      INVOICE_PAID_EVENT_TYPE,
      SUBSCRIPTION_CREATED_EVENT_TYPE,
      SUBSCRIPTION_UPDATED_EVENT_TYPE,
      CUSTOMER_UPDATED_EVENT_TYPE
      # SUBSCRIPTION_RESUMED_EVENT_TYPE
      # SUBSCRIPTION_PAUSED_EVENT_TYPE
    ].freeze
    skip_before_action :set_global_editables, raise: false
    skip_before_action :set_datalayer_actions, raise: false
    skip_before_action :set_currency, raise: false
    skip_before_action :verify_authenticity_token, raise: false
    skip_before_action :authenticate_user!, raise: false
    skip_before_action :set_locale, raise: false
    skip_before_action :redirect_to_maintenance_path_if_maintenance_mode?, raise: false
    skip_before_action :set_current_tenant_by_subdomain_and_domain, raise: false
    skip_before_action :reset_direct_checkout_session, raise: false

    def create
      return render status: 200, json: { info: 'unsupported_event' } unless SUPPORTED_EVENTS.include?(payload[:type])

      return render status: 200, json: { info: 'event_already_processed' } if stripe_event_exists?

      return render status: 200, json: { info: 'event_not_for_us' } unless account_id

      # binding.pry if current_event.type == SUBSCRIPTION_CREATED_EVENT_TYPE
      handle_event!
      render status: 200, json: {}
    rescue JSON::ParserError
      render status: 400, json: { error: 'Invalid payload' } and return
    rescue Stripe::SignatureVerificationError
      render status: 400, json: { error: 'Invalid signature' } and return
    rescue Stripe::UnexpectedEventTypeError
      render status: 200, json: { data: 'unhandled event type' } and return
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
          if payload_object[:metadata][:checkout_type] == 'yunoo_subscription'
            handle_account_deployment
          else
            handle_checkout_session_completed
          end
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
        when CUSTOMER_UPDATED_EVENT_TYPE
          handle_customer_updated
          # not handling these events for now
          # when SUBSCRIPTION_PAUSED_EVENT_TYPE
          #   handle_subscription_paused
          # when SUBSCRIPTION_RESUMED_EVENT_TYPE
          #   handle_subscription_resumed
        end

        stripe_event.update(processed_at: Time.current)
      end
    end

    def handle_account_deployment
      newly_created_account = AccountCreationService.call(
        self_register: true,
        stripe_payment_data: payload_object,
        subdomain: payload_object[:metadata][:subdomain],
        account_owner_email: payload_object[:metadata][:email],
        default_language_code: payload_object[:metadata][:default_language_code],
        default_currency_code: payload_object[:metadata][:default_currency_code],
        enterprise_features: payload_object[:metadata][:enterprise_features],
        lms_type: payload_object[:metadata][:lms_type]
      )
      AccountMailer.with(account: newly_created_account).self_registered_account_created.deliver_later
    end

    def handle_customer_updated
      return unless billable

      # we do not need to run callbacks here
      billable.billing_detail.update_columns(
        billing_detail_params
      )
    end

    def billing_detail_params
      billing_detail = billable.billing_detail

      if billing_detail.billable_kind_company?
        {
          company_name: payload_object['name'],
          contact_email: payload_object['email'],
          contact_phone: payload_object['phone'],
          line_1: payload_object['address']['line1'],
          line_2: payload_object['address']['line2'],
          city: payload_object['address']['city'],
          postal_code: payload_object['address']['postal_code'],
          country: payload_object['address']['country']
        }
      else
        {
          name: payload_object['name'],
          contact_email: payload_object['email'],
          contact_phone: payload_object['phone'],
          line_1: payload_object['address']['line1'],
          line_2: payload_object['address']['line2'],
          city: payload_object['address']['city'],
          postal_code: payload_object['address']['postal_code'],
          country: payload_object['address']['country']
        }
      end
    end

    def billable
      return @billable if @billable

      mode = payload_object['livemode'] ? 'live' : 'test'

      @billable = Organization.send("find_by_stripe_#{mode}_customer_id",
                                    payload_object['id']) || User.send("find_by_stripe_#{mode}_customer_id",
                                                                       payload_object['id'])
    end

    # can be created through quote acceptation
    def handle_subscription_created
      # maybe create a subscription here to store the object from stripe
      # link it to the right registration
      # find the registration by stripe_subscription_id
      subscription = Subscription.find_by(stripe_id: payload_object[:id])

      return unless subscription

      subscription.update(status: payload_object[:status])

      stripe_event.update(subscription_id: subscription.id)

      # update stripe event with registraiton id
      # update registration with current subscription status
    end

    # def handle_subscription_paused
    #   # we dont support this out of the box
    #   subscription = Subscription.find_by(stripe_id: payload_object[:id])
    #   return unless subscription

    #   subscription.update(status: payload_object[:status])
    #   stripe_event.update(subscription_id: subscription.id)
    #   RevokeAccessRegistrationsFromSubscriptionJob.perform_later(subscription.id, stripe_event.id)
    # end

    # we dont support this out of the box
    # def handle_subscription_resumed
    #   subscription = Subscription.find_by(stripe_id: payload_object[:id])
    #   return unless subscription

    #   subscription.update(status: payload_object[:status])
    #   stripe_event.update(subscription_id: subscription.id)
    #   GrantAccessRegistrationsFromSubscriptionJob.perform_later(subscription.id, stripe_event.id)
    # end

    # on case is not handled here
    # invoice paid online generated from quote acceptation for individual
    def handle_paid_invoice
      existing_invoice = Invoice.find_by(stripe_invoice_id: payload_object['id'])

      return handle_existing_invoice(existing_invoice) if existing_invoice
      # update invoice status

      # paid from subscription (we should create the invoice in the db too)
      return handle_paid_invoice_from_subscription if payload_object[:subscription]

      # paid from payment transaction
      handle_post_checkout_invoice
    end

    def handle_post_checkout_invoice
      Invoices::CreateFromStripePaymentIntentJob.perform_later(
        payload_object['id'],
        payload_object['payment_intent'],
        payload_object['livemode']
      )
    end

    # we should create the invoice here too
    def handle_paid_invoice_from_subscription
      Invoices::CreateFromStripeSubscriptionJob.perform_later(
        payload_object[:id],
        payload_object[:subscription],
        stripe_event.id,
        payload_object[:livemode]
      )
    end

    # if there is a subscription in the line_items we should create it
    def handle_existing_invoice(invoice)
      stripe_event.update(invoice_id: invoice.id)
      invoice.update(
        stripe_data: payload_object,
        status: payload_object[:status]
      )
      user = User.find(payload_object[:metadata][:user_id])
      if invoice.billable_type == 'Organization'
        create_organization_credits!(invoice, user)
        InvoiceMailer.with(invoice:).invoice_paid_by_organization.deliver_now
      elsif account.has_lms?
        register_customer_to_learning_items(invoice, user)
        InvoiceMailer.with(invoice:).invoice_paid_by_customer.deliver_now
      end
    end

    def register_customer_to_learning_items(invoice, user)
      IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
        learner: user,
        products_learning_items: JSON.parse(payload_object[:metadata][:products]),
        locale: payload_object[:metadata][:user_locale],
        invoice:
      )
    end

    def create_organization_credits!(invoice, user)
      Organizations::CreditsCreationService.call(
        organization_owner: user,
        products_learning_items: JSON.parse(payload_object[:metadata][:products]),
        locale: payload_object[:metadata][:user_locale],
        invoice:
      )
    end

    # https://stripe.com/docs/billing/subscriptions/webhooks#state-changes
    # when a subscriber cancels their subscription, the subscription will remain active until the end of the billing period
    # we will receive an event customer.subscription.updated with status active
    # the event will include cancel_at which is the timestamp when the subscription will be canceled
    # canceled_at which is the timestamp when the subscription was canceled

    def handle_subscription_updated
      subscription = Subscription.find_by(stripe_id: payload_object[:id])
      return unless subscription

      update_subscription(subscription)

      # case payload_object[:status]
      # when 'trialing'
      #   # The subscription is currently in a trial period and it’s safe to provision your product for your customer. The subscription transitions automatically to active when the first payment is made.
      #   registration.grant_access!
      # when 'active'
      #   binding.pry
      #   # The subscription is in good standing and the most recent payment is successful. It’s safe to provision your product for your customer.
      #   registration.grant_access!
      # when 'incomplete'
      #   # I dont think we should do anything here
      #   # A successful payment needs to be made within 23 hours to activate the subscription.
      #   # Or the payment requires action, like customer authentication.
      #   # Read more about payments that require action.
      #   # Subscriptions can also be incomplete if there’s a pending payment. In that case, the invoice status would be open_payment_pending and the PaymentIntent status would be processing.
      # when 'incomplete_expired'
      #   # The initial payment on the subscription failed and no successful payment was made within 23 hours of creating the subscription.
      #   # These subscriptions don’t bill customers.
      #   # This status exists so you can track customers that failed to activate their subscriptions.
      # when 'past_due'
      #   # When a subscription changes to past_due, notify the customer directly and ask them to update their payment details.
      #   # Stripe offers several features that help automate this process-read more about revenue recovery.
      #   # Payment on the latest finalized invoice either failed or wasn’t attempted.
      #   # The subscription continues to create invoices. Your subscription settings determine the subscription’s next state. If the invoice is still unpaid after all Smart Retries have been attempted, you can configure the subscription to move to canceled, unpaid, or leave it as past_due. To move the subscription to active, pay the most recent invoice before its due date.
      # when 'canceled'
      #   registration.revoke_access!
      #   # The subscription has been canceled. During cancellation, automatic collection for all unpaid invoices is disabled (auto_advance=false). This is a terminal state that can’t be updated.
      # when 'unpaid'
      #   # The latest invoice hasn’t been paid but the subscription remains in place. The latest invoice remains open and invoices continue to be generated but payments aren’t attempted. You should revoke access to your product when the subscription is unpaid since payments were already attempted and retried when it was past_due. To move the subscription to active, pay the most recent invoice before its due date.
      #   registration.revoke_access!
      # end
      # binding.pry
    end

    def handle_subscription_deleted
      subscription = Subscription.find_by(stripe_id: payload_object[:id])
      return unless subscription

      update_subscription(subscription)
      Subscriptions::HandleCancelationJob.perform_now(subscription.id, stripe_event.id)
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
      return unless account_id

      @account ||= Account.find(account_id)
    end

    def update_subscription(subscription)
      subscription.update(
        status: payload_object[:status],
        cancel_at: payload_object[:cancel_at] ? Time.at(payload_object[:cancel_at]) : nil,
        canceled_at: payload_object[:canceled_at] ? Time.at(payload_object[:canceled_at]) : nil,
        current_period_end: payload_object[:current_period_end] ? Time.at(payload_object[:current_period_end]) : nil,
        current_period_start: payload_object[:current_period_start] ? Time.at(payload_object[:current_period_start]) : nil
      )

      # we are always in the context of an organization here because
      # customer are not allowed to change quantity, they can only cancel
      update_subscription_quantity(subscription) if quantity_attributes_present? && subscription_quantity_changed?

      stripe_event.update(subscription_id: subscription.id)
    end

    def subscription_quantity_changed?
      !quantity_update_value&.zero?
    end

    def update_subscription_quantity(subscription)
      subscription_product_learning_items = JSON.parse(payload_object[:metadata][:products]).first.with_indifferent_access
      Organizations::UpdateSubscriptionQuantityService.call(
        subscription:,
        quantity_update_value:,
        locale: payload_object[:metadata][:user_locale],
        product_id: subscription_product_learning_items[:product_id]
      )
    end

    def account_id
      case current_event.type
      when SUBSCRIPTION_UPDATED_EVENT_TYPE, SUBSCRIPTION_CREATED_EVENT_TYPE, SESSION_COMPLETED_EVENT_TYPE, SUBSCRIPTION_DELETED_EVENT_TYPE
        payload_object[:metadata][:account_id]
      when INVOICE_PAID_EVENT_TYPE
        return payload_object[:metadata][:account_id] if payload_object[:metadata][:account_id]
        if payload_object[:lines][:data].first[:metadata][:account_id]
          return payload_object[:lines][:data].first[:metadata][:account_id]
        end
        return account_id_from_invoice_payment_transaction if payload_object[:payment_intent]
        return account_id_from_subscription if payload_object[:subscription]
      when CUSTOMER_UPDATED_EVENT_TYPE
        billable.account.id
      end
    end

    def account_id_from_invoice_payment_transaction
      PaymentTransaction.find_by("stripe_payment_intent->>'id' = ?", payload_object[:payment_intent]).account_id
    end

    def account_id_from_subscription
      Subscription.find_by(stripe_id: payload_object[:subscription]).account_id
    end

    def current_event
      connected_account = !(payload_object[:metadata][:checkout_type] == 'yunoo_subscription')
      # Ensures that this is the Stripe Webhook that emited this event
      @current_event = Stripe::ConstructEventService.call(
        request:,
        connected_account:,
        stripe_account_mode: params[:stripe_account_mode] || 'live'
      )
    end

    def quantity_attributes_present?
      payload_object.try(:[], :quantity) && previous_attributes.try(:[], :quantity)
    end

    def quantity_update_value
      payload_object[:quantity] - previous_attributes[:quantity]
    end

    def payload_object
      @payload_object ||= payload[:data][:object]
    end

    def previous_attributes
      @previous_attributes ||= payload[:data][:previous_attributes]
    end

    def payload
      @payload ||= JSON.parse(request.body.read).with_indifferent_access
    end
  end
end
