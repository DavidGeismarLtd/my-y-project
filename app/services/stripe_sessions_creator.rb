class StripeSessionsCreator
  include StripeSupport
  include Rails.application.routes.url_helpers
  def initialize(user:, cart:, checkout_type:, cancel_url: nil, success_url: nil)
    Stripe.api_key = stripe_platform_secret_key(user.account)
    @user = user
    @account = @user.account
    @checkout_type = checkout_type
    @shop = @account.shop
    @cart = cart
    @cancel_url = cancel_url
    @success_url = success_url
  end

  def perform
    Stripe::Checkout::Session.create(
      stripe_checkout_session_params.merge(stripe_customer_params),
      { stripe_account: @account.stripe_account['id'] }
    )
  end

  private

  def stripe_checkout_session_params
    return base_stripe_params.merge(subscription_params) if stripe_checkout_mode == 'subscription'

    base_stripe_params.merge(payment_params) if stripe_checkout_mode == 'payment'
  end

  def base_stripe_params
    {
      billing_address_collection: 'required',
      payment_method_types: %w[card sepa_debit],
      line_items: stripe_line_items,
      mode: stripe_checkout_mode,
      success_url: success_url_with_default,
      cancel_url: cancel_url_with_default,
      locale: I18n.locale.to_s,
      metadata: stripe_metadata,
      allow_promotion_codes: true,
      tax_id_collection: {
        enabled: true
      }
    }
  end

  def subscription_params
    {
      subscription_data: {
        application_fee_percent: 3.5
      }
    }
  end

  def payment_params
    {
      submit_type: 'pay',
      payment_intent_data: {
        application_fee_amount: ApplicationFeeCalculator.call(
          @shop,
          total_amount
        )
      }
    }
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
    find_or_create_service = StripeFindOrCreateCustomerService.new(@user)
    find_or_create_service.perform
  end

  def cart_items
    @cart_items ||= @cart.map { |item| build_cart_item(item) }
  end

  def build_cart_item(item)
    base = {
      product: Product.find(item[:product_id])
    }
    var = if item[:session_id]
            { session: Session.find(item[:session_id]) }
          elsif item[:group_id]
            { group: Group.find(item[:group_id]) }
          end
    base.merge(var)
  end

  def stripe_line_items
    @stripe_line_items ||= cart_items.map { |item| build_stripe_item(item[:product]) }
  end

  def build_stripe_item(product)
    {
      price_data: price_data(product.decorate),
      dynamic_tax_rates: dynamic_tax_rates,
      quantity: 1
    }
  end

  def price_data(product)
    return base_price_data(product) if product.stripe_checkout_mode_payment?

    base_price_data(product).merge(recurring_price_data(product)) if product.stripe_checkout_mode_subscription?
  end

  def base_price_data(product)
    {
      currency: @shop.currency,
      product_data: {
        name: product.yunoo_title_with_default,
        images: product.image_cover_url_with_fallbacks.present? ? [product.image_cover_url_with_fallbacks] : []
      },
      unit_amount: product.price_cents
    }
  end

  def recurring_price_data(product)
    {
      recurring: {
        interval: product.price_recurring_interval,
        interval_count: product.price_recurring_interval_count
      }
    }
  end

  def stripe_metadata
    @stripe_metadata ||= {
      user_locale: I18n.locale,
      shop_id: @shop.id,
      user_id: @user.id,
      account_id: @account.id,
      product_ids: product_ids,
      group_ids: group_ids,
      session_ids: session_ids
    }
  end

  def products
    @products ||= Product.where(id: product_ids)
  end

  def product_ids
    @product_ids ||= cart_items.map do |item|
      item[:product].id
    end.join(', ')
  end

  def group_ids
    @group_ids ||= cart_items.map do |item|
      item[:group]&.id
    end.join(', ')
  end

  def session_ids
    @session_ids ||= cart_items.map do |item|
      item[:session]&.id
    end.join(', ')
  end

  def success_url_with_default
    return @success_url if @success_url.present?

    Rails
      .application
      .routes
      .url_helpers
      .thank_you_url(
        locale: I18n.locale,
        host: @account.app_host
      ) + '?checkout_session_id={CHECKOUT_SESSION_ID}'
  end

  def cancel_url_with_default
    return @cancel_url if @cancel_url.present?

    return cart_url(locale: I18n.locale, host: @account.app_host) if @checkout_type == :cart

    product_url(
      products.first,
      locale: I18n.locale,
      host: @account.app_host
    )
  end

  def total_amount
    stripe_line_items.reduce(0) do |total, item|
      total + (item[:price_data][:unit_amount] * item[:quantity])
    end
  end

  def dynamic_tax_rates
    Stripe::TaxRate.list(
      { active: true },
      { stripe_account: @account.stripe_account['id'] }
    )['data'].map { |tax_rate| tax_rate['id'] }
  end
end
