class Paystack
  class CheckoutService < ApplicationService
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
      @payment_page = create_paystack_payment_page(checkout_type)
      #       {
      #   "status": true,
      #   "message": "Page created",
      #   "data": {
      #     "name": "Onipan and Hassan",
      #     "description": "",
      #     "amount": 10000,
      #     "split_code": "SPL_yqSS1FvrBz",
      #     "integration": 463433,
      #     "domain": "test",
      #     "slug": "1got2y8unp",
      #     "currency": "NGN",
      #     "type": "payment",
      #     "collect_phone": false,
      #     "active": true,
      #     "published": true,
      #     "migrate": false,
      #     "id": 1308510,
      #     "createdAt": "2023-03-21T11:44:16.412Z",
      #     "updatedAt": "2023-03-21T11:44:16.412Z"
      #   }
      # }
      # add products to the checkout page

      payment_page_client(checkout_type).add_products(
        @payment_page['data']['id'], { products: paystack_product_ids }
      )
      # return the checkout url
      "https://paystack.com/pay/#{@payment_page['data']['slug']}"
      # build the checkout url based on the response
    end

    private

    def create_paystack_payment_page(mode)
      @paystack_payment_page ||= payment_page_client(mode).create(paystack_payment_page_params)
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
        redirect_url: 'https://example.com',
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

    def payment_page_client(_mode)
      @page_client ||= ::PaystackPaymentPages.new(paystack_client(payment_mode))
    end

    def paystack_client(_mode)
      @paystack_client ||= ::Paystack::ClientService.call(account, payment_mode)
    end
  end
end
