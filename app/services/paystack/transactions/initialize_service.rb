module Paystack
  module Transactions
    class InitializeService < ApplicationService
      include Rails.application.routes.url_helpers
      attr_accessor :account, :user, :cart, :payment_mode, :currency

      def initialize(account:, user:, cart:, payment_mode:, currency:)
        self.account = account
        self.user = user
        self.cart = cart
        self.payment_mode = payment_mode
        self.currency = currency

        super()
      end

      def call
        transaction.authorization_url
      end

      private

      def transaction
        @transaction ||= paystack_client.initialize_transaction(paystack_transaction_params)
      end

      def paystack_transaction_params
        # https://paystack.com/docs/api/transaction/#initialize
        {
          amount:,
          email: user.email,
          currency:,
          metadata:,
          callback_url:
        }
      end

      def callback_url
        "#{thank_you_url(locale: I18n.locale,
                         host: account.app_host)}"
      end

      def metadata
        {
          user_locale: I18n.locale,
          user_id: user.id,
          products: cart.to_json,
          account_id: account.id
        }
      end

      # check what to do if plan

      def amount
        @amount ||= cart.map do |item|
          Product.find(item[:product_id]).default_price_without_tax_cents * (item[:quantity] || 1)
        end.reduce(:+)
      end

      def paystack_client
        @paystack_client ||= ::Paystack::ClientService.call(account, payment_mode)
      end
    end
  end
end
