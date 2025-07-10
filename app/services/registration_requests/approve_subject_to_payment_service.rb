module RegistrationRequests
  class ApproveSubjectToPaymentService < ApplicationService
    include Rails.application.routes.url_helpers
    include StripeSupport
    attr_accessor :registration_request, :account

    def initialize(registration_request)
      self.registration_request = registration_request
      self.account = registration_request.account
    end

    def call
      registration_request.update!(stripe_payment_link_data: payment_link, status: 'approved_subject_to_payment')
    end

    private

    def payment_link
      @payment_link ||= Stripe::PaymentLink.create(
        payment_link_params,
        stripe_headers(
          account: account, 
          requested_mode: registration_request.stripe_payment_link_mode
        )
      )
    end

    def payment_link_params
      { 
        line_items: registration_request.build_stripe_line_items,
        automatic_tax: {  enabled: account.global_config.stripe_tax },
        billing_address_collection: 'auto',
        restrictions: {
          # just change this to 1 after
          completed_sessions: {
            limit: 1
        }
        },
        allow_promotion_codes: true,
        after_completion: {
          type: 'redirect',
          redirect: {
            url: "#{thank_you_url(locale: account.default_language_code, host: account.app_host, registration_request_id: registration_request.id)}?checkout_session_id={CHECKOUT_SESSION_ID}"
          }
        },
        metadata: base_stripe_metadata
      }
    end


    def base_stripe_metadata
      {
        user_id: registration_request.user_id,
        registration_request_id: registration_request.id,
        products: registration_request.products_metadata.to_json,
        account_id: account.id
      }
    end
  end
end