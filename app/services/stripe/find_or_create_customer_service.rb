module Stripe
  # retrieving or creating stripe customers whichever mode TEST or live
  class FindOrCreateCustomerService < ApplicationService
    include StripeSupport
    attr_accessor(
      :user,
      :account,
      :stripe_mode
    )

    def initialize(user, stripe_mode)
      self.user = user
      self.account = user.account
      self.stripe_mode = stripe_mode
      super()
    end

    def call
      update_user_with_stripe_customer!
      stripe_customer.id
    end

    protected

    def update_user_with_stripe_customer!
      user.update!(
        "stripe_#{stripe_mode}_id": stripe_customer.id
      )
    end

    def stripe_customer
      @stripe_customer ||= find_or_create_stripe_customer
    end

    def find_or_create_stripe_customer
      if user.send("stripe_#{stripe_mode}_id").present?
        retrieve_stripe_customer
      else
        create_stripe_customer
      end
    end

    def create_stripe_customer
      Stripe::Customer.create(
        stripe_customer_params,
        stripe_account_header
      )
    end

    def retrieve_stripe_customer
      Stripe::Customer.retrieve(
        user.send("stripe_#{stripe_mode}_id"),
        stripe_account_header
      )
    end

    def stripe_customer_params
      {
        email: user.email,
        name: user.full_name
      }
    end

    def stripe_account_header
      {
        stripe_account: account.stripe_account['id'],
        api_key: stripe_platform_secret_key(
          user.account,
          stripe_mode
        )
      }
    end
  end
end
