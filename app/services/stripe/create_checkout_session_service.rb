# TO DO
# 1) Should we collect phone number here ?
# https://stripe.com/docs/payments/checkout/phone-numbers
# 2) Collect tax Ids
# https://stripe.com/docs/tax/checkout/tax-ids
# we are currently collecting but there is no way to make collection required yet :(
# 3) Upsell subscriptions
# https://stripe.com/docs/payments/checkout/upsells
# Interesting but must be configured via the stripe dashboard for now
# no way to do it programmatically
# 4) Adjustable quantity
# https://stripe.com/docs/payments/checkout/adjustable-quantity
# interesting by just passing adjustable_quantity: {enabled: true, minimum: 1, maximum: 10},
# to your line item you can let the user change the quantity on the stripe checkout page
# in our case we could enable it for all enterprise checkout actually
# however that would make the quantity param in metadata in the checkout session stale
# and we would have to check for the stripe webhook for
# line_items https://stripe.com/docs/api/checkout/sessions/line_items
# This would become the source of truth for creating OrganizationCredits :
# a) retrieve all line_items from the webhook payload
# b) for each one of them find the local product using Product.find_by([live/test]_stripe_id: item['price']['product'])
# c) create organization_credits in the following quantity item["quantity"]
# 5) CrossSell
# https://stripe.com/docs/payments/checkout/cross-sells
# interesting but must be configured via the stripe dashboard for now
# no way to do it programmatically
# it means :
# that we rely on the stripe admin to only configure upselling products that dont have a userLimit
# (to be honest they can already do it and nothing will happen so let's handle it)
# when receiving stripe webhook
# create all registrations specified in the metadata hook
# check line_items from the hook https://stripe.com/docs/api/checkout/sessions/line_items
# if there's a diff between metadata_count and line_items_count it means we have cross_selled
# for each extra item get the product using the  item['price']['product'] property
# add the user to the next available session for this product and create the registration
# 6) Panier abandonné
# https://stripe.com/docs/payments/checkout/abandoned-carts
# on s'en branle car on va le récupérer avant (au moment de la création de compte rajoutter une tickbox)
# demander le consentement pour le contenu promotionnel
#   consent_collection: {
# promotions: 'auto',
# },
# 7) adaptive pricig https://docs.stripe.com/payments/checkout/adaptive-pricing
#
#   after_expiration: {
# recovery: {
# enabled: true,
# }
# },
#  this will activate the webhook for checkout.session.expired
# with a property "url": "https://buy.stripe.com/r/live_asAb1724",
# which is a copy of the old cart
# we can then send an email to the customer so he can buy again
# offrir un code promo dans le lien de cart abodonné

# GOOD TO KNOW for customers
# enable stripe checkout url on your own domain 10$ USD
# https://stripe.com/docs/payments/checkout/custom-domains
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
      :payment_mode,
      :currency
    )

    def initialize(
      user:,
      cart:,
      checkout_type:,
      payment_mode:,
      currency: nil,
      cancel_url: nil,
      success_url: nil
    )
      self.user = user
      self.account = user.account
      self.checkout_type = checkout_type
      self.shop = account.shop
      self.currency = currency
      self.cart = cart
      self.cancel_url = cancel_url
      self.success_url = success_url
      self.payment_mode = payment_mode
      super()
    end

    def call
      Stripe::Checkout::Session.create(
        stripe_checkout_session_params,
        stripe_headers(account:, requested_mode: payment_mode)
      )
    end

    private

    def stripe_checkout_session_params
      params = base_stripe_params

      params.merge!(embedded_params) if account.stripe_checkout_ui_mode_embedded?

      params.merge!(hosted_page_params) if account.stripe_checkout_ui_mode_hosted_page?

      params.merge!(subscription_params) if %w[subscription tiered_with_subscription].include?(acquisition_mode)

      params.merge!(payment_params) if acquisition_mode == 'payment'

      params.merge!(stripe_invoicing_params) if stripe_invoicing_enabled?

      params.merge!(stripe_customer_params)

      params.merge!(custom_fields_params) if account.stripe_checkout_custom_fields_enabled?

      params.merge!(phone_number_collection_params) if account.stripe_checkout_phone_number_collection

      params
    end

    def base_stripe_params
      {
        billing_address_collection: 'required',
        currency: checkout_currency,
        line_items: stripe_line_items,
        mode: acquisition_mode,
        locale: I18n.locale.to_s,
        metadata: stripe_metadata,
        allow_promotion_codes: true,
        tax_id_collection: {
          enabled: true
        },
        automatic_tax: {
          enabled: account.global_config.stripe_tax
        }
      }
    end

    def phone_number_collection_params
      {
        phone_number_collection: {
          enabled: true
        }
      }
    end

    def hosted_page_params
      {
        success_url: success_url_with_default,
        cancel_url: cancel_url_with_default
      }
    end

    def embedded_params
      {
        ui_mode: 'embedded',
        return_url: success_url_with_default
      }
    end

    def currency_params; end

    def checkout_currency
      products_include_requested_checkout_currency? ? currency : account.default_currency.code
    end

    def products_include_requested_checkout_currency?
      return true if currency == account.default_currency.code

      products.each do |product|
        next if product.price_cents_currencies.find do |price_currency|
                  price_currency.currency == currency
                end.price_without_tax_cents&.positive?

        return false
      end
      true
    end

    def adjustable_quantity
      { enabled: adjustable_quantity_enabled  }
    end

    def adjustable_quantity_enabled
      user.organization_owner? && !acquisition_mode_tiered?
    end

    def stripe_invoicing_enabled?
      account.invoicing_service_stripe? && acquisition_mode == 'payment'
    end

    def stripe_invoicing_params
      {
        invoice_creation: {
          enabled: true,
          invoice_data: invoice_data
        }
      }
    end

    def invoice_data
     @invoice_data ||= account.stripe_invoice_data.merge!(
        CheckoutSessionInvoiceDataService.call(
          account: account,
          user: user,
          stripe_products_metadata: JSON.parse(stripe_metadata[:products])
        )
      )
    end

    def subscription_params
      {
        subscription_data: {
          application_fee_percent: subscription_application_fee_percent,
          metadata: stripe_metadata
        }
      }
    end

    def custom_fields_params
      if user.is_a?(OrganizationOwner)
        { custom_fields: account.stripe_checkout_custom_fields_company_configuration }
      else
        { custom_fields: account.stripe_checkout_custom_fields_indidividual_configuration }
      end
    end

    def subscription_application_fee_percent
      if account.yunoo_subscription_model == 'subscription'
        shop.payment_config['first_tier_percentage']
      else
        0
      end
    end

    def payment_params
      payment_base_params = { submit_type: 'pay' }
      payment_base_params.merge!(payment_intent_data) if account.stripe_account_kind_connected?
      payment_base_params
    end

    def payment_intent_data
      {
        payment_intent_data: {
          application_fee_amount:
        }
      }
    end

    def application_fee_amount
      if account.yunoo_subscription_model == 'subscription'
        ApplicationFeeCalculator.call(
          shop,
          subtotal
        )
      else
        0
      end
    end

    def acquisition_mode_tiered?
      products.any?(&:acquisition_mode_tiered?)
    end

    def acquisition_mode
      product_modes = products.pluck(:acquisition_mode)
      @acquisition_mode ||= if product_modes.any? do |mode|
                                 %w[subscription tiered_with_subscription].include?(mode)
                               end
                              'subscription'
                            else
                              'payment'
                            end
    end

    def stripe_customer_params
      {
        customer: find_or_create_stripe_customer,
        customer_update: {
          name: 'auto',
          address: 'auto'
        }
      }
    end

    def find_or_create_stripe_customer
      Stripe::FindOrCreateCustomerService.call(
        billable:,
        stripe_mode: payment_mode
      )
    end

    def billable
      if user.respond_to?(:organization) && user.organization
        user.organization
      else
        user
      end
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
      # prices are handled automatically in stripe only for tiered with subscription
      # tarification echelonnée recurrente en francaise
      # thus for this kind of acquisition mode we build the different tiers
      # and we dont allow modification of the quantity in the stripe checkout page
      if item[:product].acquisition_mode_tiered?
        build_stripe_tiered_item(item)
      else
        build_stripe_default_item(item)
      end
    end

    def build_stripe_tiered_item(item)
      {
        quantity: item[:quantity],
        price_data: {
          currency: checkout_currency,
          product: item[:product].send("stripe_#{payment_mode}_product_id"),
          unit_amount: item[:product].tier_for_quantity(item[:quantity]).price_without_tax_cents,
          tax_behavior: 'exclusive'
        }
      }
    end

    def build_stripe_default_item(item)
      {
        price: item[:product].send("stripe_#{payment_mode}_price_id"),
        quantity: item[:quantity],
        adjustable_quantity:
      }
    end

    def stripe_metadata
      @stripe_metadata ||= base_stripe_metadata.merge(organization_metadata)
    end

    def cart_with_stripe_prices
      @cart_with_stripe_prices ||= cart.map do |item|
        item.merge(
          stripe_price_id: ::Product.find(item[:product_id]).send("stripe_#{payment_mode}_price_id")
        )
      end
    end

    def base_stripe_metadata
      {
        user_locale: I18n.locale,
        shop_id: shop.id,
        user_id: user.id,
        products: cart_with_stripe_prices.to_json,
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
        total + (item[:product].default_price_without_tax_cents * item[:quantity].to_i)
      end
    end
  end
end
