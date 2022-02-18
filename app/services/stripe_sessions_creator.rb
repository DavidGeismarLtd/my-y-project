class StripeSessionsCreator
  include StripeSupport
  include Rails.application.routes.url_helpers
  def initialize(user:, account:, cart:, shop:, checkout_type:, cancel_url: nil, success_url: nil)
    Stripe.api_key = stripe_platform_secret_key(account)
    @account = account
    @checkout_type = checkout_type
    @user = user
    @shop = shop
    @cart = cart
    @options = build_options
    @account = user.account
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
    {
      billing_address_collection: 'required',
      payment_method_types: %w[card sepa_debit],
      line_items: stripe_line_items,
      mode: 'payment',
      success_url: success_url_with_default,
      cancel_url: cancel_url_with_default,
      locale: I18n.locale.to_s,
      submit_type: 'pay',
      metadata: @options[:metadata],
      allow_promotion_codes: true,
      tax_id_collection: {
        enabled: true
      },
      payment_intent_data: {
        application_fee_amount: ApplicationFeeCalculator.call(
          @shop,
          total_amount
        )
      }
    }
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

  def stripe_line_items
    @stripe_line_items ||= format_for_stripe(@options[:line_items])
  end

  def build_options
    {
      currency: @shop.currency,
      line_items: cart_items.map { |cart_item| build_line_item(cart_item) },
      host: app_host,
      metadata: build_stripe_metadata
    }
  end

  def build_stripe_metadata
    {
      user_locale: I18n.locale,
      shop_id: @shop.id,
      user_id: @user.id,
      account_id: @account.id,
      product_ids: product_ids,
      group_ids: group_ids,
      session_ids: session_ids
    }
  end

  def product_ids
    cart_items.map do |item|
      item[:product].id
    end.join(', ')
  end

  def group_ids
    cart_items.map do |item|
      item[:group]&.id
    end.join(', ')
  end

  def session_ids
    cart_items.map do |item|
      item[:session]&.id
    end.join(', ')
  end

  def build_line_items
    cart_items.map { |cart_item| build_line_item(cart_item) }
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

  def build_line_item(cart_item)
    {
      product_name: product_name(cart_item),
      product_image_url: image_cover_url(cart_item),
      amount: cart_item[:product].price_cents,
      quantity: 1
    }
  end

  def product_name(cart_item)
    if cart_item[:session]
      cart_item[:session].program.yunoo_title
    elsif cart_item[:group]
      cart_item[:group].yunoo_title
    end
  end

  def success_url_with_default
    return @success_url if @success_url.present?

    Rails
      .application
      .routes
      .url_helpers
      .thank_you_url(
        locale: I18n.locale,
        host: @options[:host]
      ) + '?checkout_session_id={CHECKOUT_SESSION_ID}'
  end

  def cancel_url_with_default
    return @cancel_url if @cancel_url.present?

    return cart_url(locale: I18n.locale, host: @options[:host]) if @checkout_type == :cart

    program = Product.find(@options[:metadata][:product_ids]).item
    program_url(
      program.id,
      locale: I18n.locale,
      host: @options[:host]
    )
  end

  def total_amount
    stripe_line_items.reduce(0) do |total, item|
      total + item[:price_data][:unit_amount] * item[:quantity]
    end
  end

  def dynamic_tax_rates
    Stripe::TaxRate.list(
      { active: true },
      { stripe_account: @account.stripe_account['id'] }
    )['data'].map { |tax_rate| tax_rate['id'] }
  end

  def format_for_stripe(line_items)
    line_items.map do |line_item|
      {
        price_data: {
          currency: @options[:currency],
          product_data: {
            name: line_item[:product_name],
            images: line_item[:product_image_url].present? ? [line_item[:product_image_url]] : []
          },
          unit_amount: line_item[:amount]
        },
        dynamic_tax_rates: dynamic_tax_rates,
        quantity: line_item[:quantity]
      }
    end
  end

  def app_host
    port = Rails.env.development? ? ':3000' : nil
    "#{@account.subdomain}.#{@account.domain}#{port}"
  end

  def image_cover_url(cart_item)
    item = cart_item[:product].item
    item.image_cover.attached? ? item.image_cover.service_url : Program::DEFAULT_IMG_COVER
  end
end
