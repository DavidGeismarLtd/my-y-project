# frozen_string_literal: true

module Stripe
  class UnexpectedEventTypeError < StandardError; end
  class MissingAccountIdError < StandardError; end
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
    skip_before_action :set_catalog, raise: false

    def create
      return render status: 200, json: { info: 'unsupported_event' } unless SUPPORTED_EVENTS.include?(payload[:type])

      return render status: 200, json: { info: 'event_already_processed' } if stripe_event_exists?

      return render status: 200, json: { info: 'event_not_for_us' } unless account_id

      handle_event!
      render status: 200, json: {}
    rescue JSON::ParserError
      render status: 400, json: { error: 'Invalid payload' } and return
    rescue Stripe::SignatureVerificationError
      render status: 400, json: { error: 'Invalid signature' } and return
    rescue Stripe::UnexpectedEventTypeError
      render status: 200, json: { data: 'unhandled event type' } and return
    rescue Stripe::MissingAccountIdError
      render status: 200, json: { info: 'Missing account id - event ignored' } and return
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
          handle_subscription_created
        when INVOICE_PAID_EVENT_TYPE
          handle_paid_invoice
        when SUBSCRIPTION_UPDATED_EVENT_TYPE
          handle_subscription_updated
        when CUSTOMER_UPDATED_EVENT_TYPE
          handle_customer_updated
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
      subscription = Subscription.find_by(stripe_id: payload_object[:id])

      return unless subscription

      subscription.update(status: payload_object[:status])

      stripe_event.update(subscription_id: subscription.id)

      # update stripe event with registraiton id
      # update registration with current subscription status
    end

    # on case is not handled here
    # invoice paid online generated from quote acceptation for B2B
    def handle_paid_invoice
      # the invoice should be created if it does not exist
      # accesses or organizations_credits should be created
      Rails.logger.info "Invoice paid: #{payload_object['id']}"
      #log payload object
      Rails.logger.info "Invoice payload: #{payload_object.inspect}"
      # log metadata
      Rails.logger.info "Invoice metadata: #{payload_object[:metadata].inspect}"
      if payload_object[:metadata][:billing_reason] == 'yunoo_checkout_session'
        Rails.logger.info "Post payment invoice with billing reason Invoice paid from checkout session: #{payload_object['id']}"
        Rails.logger.info "Invoice payload: #{payload_object.inspect}"
        # just creates the invoice and links it to the right payment transaction
        # no need to deliver access
        handle_post_checkout_invoice
      # invoice request cannot be for a subscription because stripe does not support it
      # invoice paid online generate from the invoice_request feature
      elsif %w[from_yunoo_invoice_request
               from_yunoo_accepted_quote].include?(payload_object[:metadata][:billing_reason])
        # invoice already exists, we should just deliver access
        handle_invoice_from_request
      end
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
      # create the invoice and if payload_object[:billing_reason] == 'subscription_create'
      # we should create the subscription and open access
      Invoices::CreateFromStripeSubscriptionJob.perform_later(
        payload_object[:id],
        payload_object[:subscription],
        stripe_event.id,
        payload_object[:livemode]
      )
    end

    # if there is a subscription in the line_items we should create it
    def handle_invoice_from_request
      # should be a find or create
      invoice = Invoice.find_by(stripe_invoice_id: payload_object['id'])
      stripe_event.update(invoice_id: invoice.id)
      invoice.update(
        stripe_data: payload_object,
        status: payload_object[:status]
      )
      user = User.find(payload_object[:metadata][:user_id])
      # if invoice is linked to subscription, we should create the subscription
      if payload_object[:subscription]
        # creates the subscription and associate it to the invoice
        ::Stripe::Subscriptions::FindOrCreateFromPaidInvoiceService.call(
          invoice:
        )
      end

      # dont deliver access if the invoice is a subscription update
      return if payload_object[:subscription] && payload_object[:billing_reason] != 'subscription_create'

      invoice.reload
      deliver_access_or_credits_from_invoice_payment(invoice, user)
      broadcast_invoice(invoice)
    end

    # check the case where Customer buys access once then cancels the subscription, then rebuys
    def deliver_access_or_credits_from_invoice_payment(invoice, user)
      if invoice.billable_type == 'Organization'
        create_organization_credits!(invoice, user)
        InvoiceMailer.with(invoice:).invoice_paid_by_organization.deliver_now
      elsif account.has_lms?
        register_customer_to_learning_items(invoice, user)
        InvoiceMailer.with(invoice:).invoice_paid_by_customer.deliver_now
      end
    end

    def broadcast_invoice(invoice)
      Turbo::StreamsChannel.broadcast_replace_to(
        "invoice_#{invoice.id}",
        target: "invoice_details_#{invoice.id}",
        partial: 'invoices/details',
        locals: { invoice:, account: }
      )
    end

    def register_customer_to_learning_items(invoice, user)
      IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
        learner: user,
        products_learning_items: JSON.parse(payload_object[:metadata][:products]),
        locale: payload_object[:metadata][:user_locale],
        invoice:,
        registration_originator: invoice.subscription
      )
    end

    def create_organization_credits!(invoice, user)
      Organizations::CreditsCreationService.call(
        organization_owner: user,
        products_learning_items: JSON.parse(payload_object[:metadata][:products]),
        locale: payload_object[:metadata][:user_locale],
        invoice:,
        subscription: invoice.subscription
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
      unless account_id
        error_message = "Missing account id. Payload: #{payload_object.inspect}"
        raise Stripe::MissingAccountIdError, error_message
      end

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
      id = payload_object[:metadata][:account_id]
      if id.present?
        id
      elsif billable&.account
        billable.account.id
      else
        raise Stripe::MissingAccountIdError, "No account id found in payload or billable object for event #{current_event.id}"
      end
    end

    def current_event
      # account = Account.find_by(
      #   domain: request.domain,
      #   subdomain: request.subdomain
      # )
      # Ensures that this is the Stripe Webhook that emited this event
      # badly named param shoudl be stripe_event_mode
      # log Stripe account mode
      Rails.logger.info "Stripe account mode: #{params[:stripe_account_mode]}"
      @current_event = Stripe::ConstructEventService.call(
        request:,
        account:,
        stripe_event_mode: params[:stripe_account_mode] || 'live'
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
