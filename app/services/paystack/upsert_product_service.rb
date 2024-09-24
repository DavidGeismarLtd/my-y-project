class Paystack
  class UpsertProductService < ApplicationService
    MODES = %w[test].freeze
    attr_accessor :product, :account

    def initialize(product:)
      self.product = product
      self.account = product.account
      puts("product_id: #{product.id}")
      puts("account: #{account}")
      super()
    end

    def call
      # how do we handle multicurrncy
      MODES.each(
        &method(:create_or_update_product)
      )
    end

    protected

    def create_or_update_product(mode)
      if product.send("paystack_#{mode}_product_id")
        update_paystack_product(mode)
      else
        create_paystack_product(mode)
      end
    end

    def create_paystack_product(mode)
      paystack_product = product_client(mode).create(paystack_product_params)
      product.update_column("paystack_#{mode}_product_id", paystack_product['data']['id'])
    end

    def update_paystack_product(mode)
      product_client(mode).update(
        product.send("paystack_#{mode}_product_id"),
        paystack_product_params
      )
    end

    def paystack_product_params
      {
        name: product.paystack_product_name,
        description: product.paystack_product_description,
        # is it price with or without tax?
        price: product.default_price_with_tax_cents,
        # to change when multicurrency
        currency: account.default_currency_code,
        unlimited: true
      }
    end

    def product_client(mode)
      @product_client ||= ::PaystackProducts.new(paystack_client(mode))
    end

    def paystack_client(mode)
      @paystack_client ||= ::Paystack::ClientService.call(account, mode)
    end
  end
end
