module Paystack
  class CheckoutService < ApplicationService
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
      self.payment_mode = 'test'
    end

    def call
      paystack_client.add_products_to_page(
        payment_page.id, { products: paystack_product_ids }
      )
      # return the checkout url
      "https://paystack.com/pay/#{payment_page.slug}"
      # build the checkout url based on the response
    end

    private

    def payment_page
      @payment_page ||= paystack_client.create_page(paystack_payment_page_params)
    end

    def paystack_payment_page_params
      # https://paystack.com/docs/api/page/#create
      {
        name: 'Checkout Page',
        description: 'Some checkout page',
        # amount: 10000,
        currency:,
        slug: SecureRandom.hex(10),
        type: 'product',
        # plan: "",
        fixed_amount: true,
        metadata: base_paystack_metadata,
        redirect_url: "#{thank_you_url(locale: I18n.locale,
                                       host: account.app_host)}?checkout_session_id={CHECKOUT_SESSION_ID}",
        # split_code: "SPL_yqSS1FvrBz",
        notification_email: user.email,
        collect_phone: true
        # custom_fields: [],
      }
    end

    def base_paystack_metadata
      {
        user_locale: I18n.locale,
        user_id: user.id,
        products: cart_with_paystack_products.to_json,
        account_id: account.id
      }
    end

    def paystack_product_ids
      cart_with_paystack_products.map { |item| item[:paystack_product_id].to_i }
    end

    def cart_with_paystack_products
      @cart_with_paystack_products ||= cart.map do |item|
        item.merge(
          paystack_product_id: ::Product.find(item[:product_id]).send("paystack_#{payment_mode}_product_id")
        )
      end
    end

    def paystack_client
      @paystack_client ||= ::Paystack::ClientService.call(account, payment_mode)
    end
  end
end
