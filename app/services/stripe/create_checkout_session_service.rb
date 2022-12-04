module Stripe
  class CreateCheckoutSessionService < ApplicationService
    include StripeSupport
    include Rails.application.routes.url_helpers
    attr_accessor(
      :user,
      :account,
      :checkout_type,
      :shop,
      :cart,
      :cancel_url,
      :success_url,
      :stripe_payment_mode
    )

    def initialize(
      user:,
      cart:,
      checkout_type:,
      stripe_payment_mode:,
      cancel_url: nil,
      success_url: nil
    )
      self.user = user
      self.account = user.account
      self.checkout_type = checkout_type
      self.shop = account.shop
      self.cart = cart
      self.cancel_url = cancel_url
      self.success_url = success_url
      self.stripe_payment_mode = stripe_payment_mode
      super()
    end

    def call
      Stripe::Checkout::Session.create(
        stripe_checkout_session_params.merge(stripe_customer_params),
        {
          api_key: 'sk_test_51IswTfJY46QUBV72TkEO6Rb0CEViQ1zIjl7Gr9LSJPsHZwJMETMOujIVRi9jtMrhGZyfRJcQquGG9yYqzqaW2PgU00JhKvzxAm',
          stripe_account: 'acct_1Lc8s1AR2BXLFdw0'
        }
      )
    end

    private

    def stripe_api_key
      stripe_platform_secret_key(
        user.account,
        stripe_payment_mode
      )
    end

    def stripe_checkout_session_params
      return base_stripe_params.merge(subscription_params) if stripe_checkout_mode == 'subscription'

      base_stripe_params.merge(payment_params) if stripe_checkout_mode == 'payment'
    end

    def base_stripe_params
      {
        billing_address_collection: 'required',
        payment_method_types:,
        line_items: stripe_line_items,
        mode: stripe_checkout_mode,
        success_url: success_url_with_default,
        cancel_url: cancel_url_with_default,
        locale: I18n.locale.to_s,
        metadata: stripe_metadata,
        allow_promotion_codes: true,
        tax_id_collection: {
          enabled: true
        },
        automatic_tax: {
          enabled: true
        }
      }
    end

    def subscription_params
      {
        subscription_data: {
          application_fee_percent: 7.5
        }
      }
    end

    def payment_method_types
      return %w[card] if shop.currency.downcase == 'eur'

      %w[card]
    end

    def payment_params
      {
        submit_type: 'pay',
        payment_intent_data: {
          application_fee_amount:
        }
      }
    end

    def application_fee_amount
      ApplicationFeeCalculator.call(
        shop,
        subtotal
      )
    end

    def stripe_checkout_mode
      product_modes = products.pluck(:stripe_checkout_mode)
      @stripe_checkout_mode ||= product_modes.include?('subscription') ? 'subscription' : 'payment'
    end

    def stripe_customer_params
      unless @user.guest
        return {
          customer: find_or_create_stripe_customer,
          customer_update: {
            name: 'auto',
            address: 'auto'
          }
        }
      end
      {}
    end

    def find_or_create_stripe_customer
      Stripe::FindOrCreateCustomerService.call(
        user,
        stripe_payment_mode
      )
    end

    def cart_items
      @cart_items ||= cart.map { |item| build_cart_item(item) }
    end

    def build_cart_item(item)
      {
        product: ::Product.find(item[:product_id]),
        learning_item: ::GlobalID::Locator.locate(item[:learning_item_global_id]),
        quantity: item[:quantity] || 1
      }
    end

    def stripe_line_items
      @stripe_line_items ||= cart_items.map { |item| build_stripe_item(item) }
    end

    def build_stripe_item(item)
      {
        price: item[:product].send("stripe_#{stripe_payment_mode}_price_id"),
        quantity: item[:quantity]
      }
    end

    def stripe_metadata
      @stripe_metadata ||= base_stripe_metadata.merge(organization_metadata)
    end

    def base_stripe_metadata
      {
        user_locale: I18n.locale,
        shop_id: shop.id,
        user_id: user.id,
        products: cart.to_json,
        account_id: account.id
      }
    end

    def organization_metadata
      return { organization_id: user.organization_id } if user.organization_owner?

      {}
    end

    def products
      @products ||= ::Product.where(id: product_ids)
    end

    def product_ids
      @product_ids ||= cart.pluck(:product_id)
    end

    def success_url_with_default
      return success_url if success_url.present?

      "#{thank_you_url(locale: I18n.locale, host: account.app_host)}?checkout_session_id={CHECKOUT_SESSION_ID}"
    end

    def cancel_url_with_default
      return cancel_url if cancel_url.present?
      return cart_url(locale: I18n.locale, host: account.app_host) if checkout_type == :cart

      product_url(
        products.first,
        locale: I18n.locale,
        host: account.app_host
      )
    end

    def subtotal
      cart_items.reduce(0) do |total, item|
        total + (item[:product].price_without_tax_cents * item[:quantity].to_i)
      end
    end
  end
end
