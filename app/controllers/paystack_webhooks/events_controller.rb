# frozen_string_literal: true

module Paystack
  class UnexpectedEventTypeError < StandardError; end
end

module PaystackWebhooks
  # controller receiving paystack events from webhoo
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
      return render status: 200, json: { info: 'unsupported_event' } unless SUPPORTED_EVENTS.include?(event_type)

      return render status: 200, json: { info: 'event_already_processed' } if paystack_event_exists?

      # return render status: 200, json: { info: 'event_not_for_us' } unless account_id

      handle_event!

      render status: 200, json: {}
      # rescue JSON::ParserError
      #   render status: 400, json: { error: 'Invalid payload' } and return
      # rescue paystack::SignatureVerificationError
      #   render status: 400, json: { error: 'Invalid signature' } and return
      # rescue paystack::UnexpectedEventTypeError
      #   render status: 200, json: { data: 'unhandled event type' } and return
    end

    #     {"id"=>4267268117,
    #  "domain"=>"test",
    #  "status"=>"success",
    #  "reference"=>"T450742928330768",
    #  "amount"=>15000,
    #  "message"=>nil,
    #  "gateway_response"=>"Successful",
    #  "paid_at"=>"2024-10-12T10:31:32.000Z",
    #  "created_at"=>"2024-10-12T10:30:46.000Z",
    #  "channel"=>"card",
    #  "currency"=>"ZAR",
    #  "ip_address"=>"143.58.159.84",
    #  "metadata"=>{"referrer"=>"https://paystack.com/pay/24b812ccba6ce56e6d9f"},
    #  "fees_breakdown"=>nil,
    #  "log"=>nil,
    #  "fees"=>616,
    #  "fees_split"=>nil,
    #  "authorization"=>
    #   {"authorization_code"=>"AUTH_l1x63yolm9",
    #    "bin"=>"408408",
    #    "last4"=>"4081",
    #    "exp_month"=>"12",
    #    "exp_year"=>"2030",
    #    "channel"=>"card",
    #    "card_type"=>"visa ",
    #    "bank"=>"TEST BANK",
    #    "country_code"=>"ZA",
    #    "brand"=>"visa",
    #    "reusable"=>true,
    #    "signature"=>"SIG_oah456DVEFfoFWY6r4gO",
    #    "account_name"=>nil,
    #    "receiver_bank_account_number"=>nil,
    #    "receiver_bank"=>nil},
    #  "customer"=>{"id"=>196635650, "first_name"=>"DI", "last_name"=>"DO", "email"=>"di@gamil.com", "customer_code"=>"CUS_fh60wes3h72q9r9", "phone"=>"928383838", "metadata"=>nil, "risk_action"=>"default", "international_format_phone"=>"+928383838"},
    #  "plan"=>{},
    #  "subaccount"=>{},
    #  "split"=>{},
    #  "order_id"=>nil,
    #  "paidAt"=>"2024-10-12T10:31:32.000Z",
    #  "requested_amount"=>15000,
    #  "pos_transaction_data"=>nil,
    #  "source"=>{"type"=>"web", "source"=>"checkout", "entry_point"=>"request_inline", "identifier"=>nil}}

    private

    def paystack_event_exists?
      ActsAsTenant.without_tenant do
        PaystackEvent.find_by(paystack_event_id: event_data['id'])
      end
    end

    def handle_event!
      case event_type
      when CHARGE_SUCCEEDED_EVENT_TYPE
        handle_charge_succeeded
      end
      # paystack_event.update(processed_at: Time.current)
    end

    def handle_charge_succeeded
      Paystack::HandleChargeSucceededService.call(
        paystack_event:,
        payment_page:,
        account:
      )
    end

    def paystack_event
      @paystack_event ||= PaystackEvent.create!(
        account:,
        paystack_event_id: event_data['id'],
        data: current_event
      )
    end

    def payment_page
      @payment_page ||= Paystack::FetchPaymentPageService.call(
        account:,
        page_url: event_data['metadata']['referrer'],
        payment_mode: 'test'
      )
    end

    def account
      @account ||= if Rails.env.development?
                     Account.find_by_subdomain('riseup-en-zar-maglev-with-paystack-enterprise')
                   else
                     ActsAsTenant.current_tenant
                   end
    end

    def event_data
      @event_data ||= current_event['data']
    end

    def event_type
      @event_type ||= current_event['event']
    end

    def current_event
      @current_event ||= JSON.parse(request.body.read).with_indifferent_access
    end
  end
end
