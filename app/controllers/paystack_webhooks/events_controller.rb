# frozen_string_literal: true

module Paystack
  class UnexpectedEventTypeError < StandardError; end
end

module PaystackWebhooks
  # controller receiving stripe events from webhoo
  # Order in which events are received:
  # 1. checkout.session.completed
  # 2. customer.subscription.created
  # 3. invoice.paid
  # 4. customer.subscription.updated

  class EventsController < ApplicationController
    CHARGE_SUCCEEDED_EVENT_TYPE = 'charge.success'

    SUPPORTED_EVENTS = [
      CHARGE_SUCCEEDED_EVENT_TYPE
      # SESSION_COMPLETED_EVENT_TYPE,
      # SUBSCRIPTION_DELETED_EVENT_TYPE,
      # INVOICE_PAID_EVENT_TYPE,
      # SUBSCRIPTION_CREATED_EVENT_TYPE,
      # SUBSCRIPTION_UPDATED_EVENT_TYPE,
      # CUSTOMER_UPDATED_EVENT_TYPE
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
      binding.pry
      return render status: 200, json: { info: 'unsupported_event' } unless SUPPORTED_EVENTS.include?(event_type)

      # return render status: 200, json: { info: 'event_already_processed' } if stripe_event_exists?

      # return render status: 200, json: { info: 'event_not_for_us' } unless account_id

      handle_event!

      render status: 200, json: {}
      # rescue JSON::ParserError
      #   render status: 400, json: { error: 'Invalid payload' } and return
      # rescue Stripe::SignatureVerificationError
      #   render status: 400, json: { error: 'Invalid signature' } and return
      # rescue Stripe::UnexpectedEventTypeError
      #   render status: 200, json: { data: 'unhandled event type' } and return
    end

    private

    def paystack_event_exists?
      ActsAsTenant.without_tenant do
        StripeEvent.find_by(stripe_event_id: event_data['id'])
      end
    end

    def handle_event!
      case event_type
      when CHARGE_SUCCEEDED_EVENT_TYPE
        handle_charge_succeeded
      end
      # stripe_event.update(processed_at: Time.current)
    end

    def handle_charge_succeeded
      if user.is_a?(Customer)
        register_customer_to_learning_items(user)
      elsif user.is_a?(OrganizationOwner)
        create_organization_credits!(user)
      end
    end

    def register_customer_to_learning_items(user)
      binding.pry
      IndividualLearners::CreateAndRegisterLearnerToLearningItemsService.call(
        learner: user,
        products_learning_items: JSON.parse(page_metadata[:products]),
        locale: page_metadata[:user_locale],
        invoice: nil
      )
    end

    def create_organization_credits!(user)
      Organizations::CreditsCreationService.call(
        organization_owner: user,
        products_learning_items: JSON.parse(page_metadata[:products]),
        locale: page_metadata[:user_locale],
        invoice: nil
      )
    end

    def payment_transaction
      binding.pry
      @payment_transaction ||= PaymentTransaction.find_or_create_by!(
        stripe_checkout_session_id: expanded_checkout_session['id']
      ) do |pt|
        pt.account = account
        pt.user = user
        pt.shop = account.shop
        pt.organization_id = organization_id
        pt.total_with_tax_cents = expanded_checkout_session.amount_total.to_i
        pt.total_without_tax_cents = expanded_checkout_session.amount_subtotal
        pt.total_discount_cents = expanded_checkout_session.total_details['amount_discount'].to_i
        pt.total_tax_cents = expanded_checkout_session.total_details['amount_tax'].to_i
        pt.application_fee_amount = expanded_checkout_session.payment_intent.try(:[], 'application_fee_amount')&.to_i
        pt.stripe_payment_intent = expanded_checkout_session.payment_intent
        pt.stripe_checkout_session = expanded_checkout_session
        pt.paystack_event = paystack_event
        pt.mode = payment_transaction_mode
      end
    end

    # def paystack_event
    #   @stripe_event ||= PaystackEvent.create!(
    #     account:,
    #     stripe_event_id: event_data['id'],
    #     data: current_event
    #   )
    # end

    def user
      @user ||= User.find_by(id: page_metadata[:user_id])
    end

    def account
      @account ||= if Rails.env.development?
                     Account.find_by_subdomain('riseup-en-zar-maglev-with-paystack-enterprise')
                   else
                     ActsAsTenant.current_tenant
                   end
    end

    def page_metadata
      @page_metadata ||= Paystack::FetchPageMetadataService.call(
        account:,
        page_url: event_data['metadata']['referrer'],
        payment_mode: 'test'
      )
    end

    def event_data
      @event_data ||= current_event['data']
    end

    def event_type
      @event_type ||= current_event['event']
    end

    def current_event
      @payload ||= JSON.parse(request.body.read).with_indifferent_access
    end
  end
end
