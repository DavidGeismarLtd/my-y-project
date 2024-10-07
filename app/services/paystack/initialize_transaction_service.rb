module Paystack
  class InitializeTransactionService < ApplicationService
    include Rails.application.routes.url_helpers

    attr_accessor :user, :cart, :checkout_type, :account, :payment_mode, :currency

    def initialize(
      user:,
      cart:,
      checkout_type:,
      payment_mode:,
      currency:
    )
      super()
      self.currency = currency
      self.user = user
      self.cart = cart
      self.checkout_type = checkout_type
      self.account = user.account
      self.payment_mode = payment_mode
    end

    def call
      # create a checkout page
      @payment_page = initialize_transaction(checkout_type)
    end

    private

    def create_paystack_payment_page(mode)
      @paystack_payment_page ||= payment_page_client(mode).create(paystack_payment_page_params)
    end

    # https://paystack.com/docs/api/transaction/#initialize
    def transaction_params
      {
        email: user.email,
        amount: cart_total,
        currency:,
        reference: SecureRandom.hex(10),
        callback_url: "#{thank_you_url(locale: I18n.locale, host: account.app_host)}",
        metadata: base_paystack_metadata

      }
    end
  end
end
