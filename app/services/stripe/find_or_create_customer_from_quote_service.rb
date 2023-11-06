module Stripe
  # retrieving or creating stripe customers whichever mode TEST or live
  class FindOrCreateCustomerFromQuoteService < ApplicationService
    include StripeSupport
    attr_accessor(
      :quote,
      :user,
      :stripe_mode,
      :account
    )

    def initialize(quote:, stripe_mode:)
      self.quote = quote
      self.user = quote.user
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
      if user.send("stripe_#{stripe_mode}_id").nil?
        create_stripe_customer
      else
        retrieve_stripe_customer
      end
    end

    def create_stripe_customer
      stripe_customer = Stripe::Customer.create(
        stripe_customer_params,
        stripe_headers(account:, requested_mode: stripe_mode)
      )
      user.update_attribute("stripe_#{stripe_mode}_id", stripe_customer.id)
      stripe_customer
    end

    def retrieve_stripe_customer
      Stripe::Customer.list({ limit: 1, email: user.email },
                            stripe_headers(account: quote.account, requested_mode: stripe_mode))&.data&.first
    end

    def stripe_customer_params
      {
        email: user.email,
        name: customer_name,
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
      if user.organization_owner?
        quote.company_name
      else
        quote.customer_full_name
      end
    end
  end
end
