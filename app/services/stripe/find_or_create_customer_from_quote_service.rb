module Stripe
  # retrieving or creating stripe customers whichever mode TEST or live
  class FindOrCreateCustomerFromQuoteService < ApplicationService
    include StripeSupport
    attr_accessor(
      :quote,
      :stripe_mode,
      :account
    )

    def initialize(quote:, stripe_mode:)
      self.quote = quote
      self.account = quote.account
      self.stripe_mode = stripe_mode
      super()
    end

    def call
      stripe_customer.id
    end

    protected

    def stripe_customer
      @stripe_customer ||= find_or_create_stripe_customer
    end

    def find_or_create_stripe_customer
      stipe_cus = retrieve_stripe_customer
      return stipe_cus if stipe_cus

      create_stripe_customer
    end

    def create_stripe_customer
      Stripe::Customer.create(
        stripe_customer_params,
        stripe_headers(account:, requested_mode: stripe_mode)
      )
    end

    def retrieve_stripe_customer
      Stripe::Customer.list({ limit: 1, email: @quote.email },
                            stripe_headers(account: @quote.account, requested_mode: stripe_mode))&.data&.first
    end

    def stripe_customer_params
      {
        email: quote.email,
        name: quote.customer_full_name,
        phone: quote.phone,
        address: {
          city: quote.city,
          country: quote.country,
          line1: quote.line_1,
          line2: quote.line_2,
          postal_code: quote.postal_code
        }
      }
    end

    def customer_name
      if quote.company_name.present?
        quote.company_name
      else
        quote.customer_full_name
      end
    end
  end
end
