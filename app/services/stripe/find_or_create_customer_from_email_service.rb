module Stripe
  # retrieving or creating stripe customers whichever mode TEST or live
  class FindOrCreateCustomerFromEmailService < ApplicationService
    include StripeSupport
    attr_accessor(
      :user_email,
      :user_full_name,
      :account,
      :stripe_mode
    )

    def initialize(user_email:, user_full_name:, account:, stripe_mode:)
      self.user_email = user_email
      self.user_full_name = user_full_name
      self.account = account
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
      Stripe::Customer.list({ limit: 1, email: user_email },
                            stripe_headers(account:, requested_mode: stripe_mode))&.data&.first
    end

    def stripe_customer_params
      {
        email: user_email,
        name: user_full_name
      }
    end
  end
end
