class StripeSessionsCreator
  include StripeSupport
  include Rails.application.routes.url_helpers
  def initialize(user, cart, shop, checkout_type)
    Stripe.api_key = stripe_platform_secret_key(user.account)
    @checkout_type = checkout_type
    @user = user
    @shop = shop
    @cart_items = cart.map { |item| build_cart_item(item) }
    @options = build_options(user, @cart_items)
    @account = user.account
    @tax_rate_ids = Stripe::TaxRate.list(
      { active: true },
      { stripe_account: user.account.stripe_account['id'] }
    )['data'].map { |tax_rate| tax_rate['id'] }
    @formatted_items = format_for_stripe(@options[:line_items])
  end

  def perform
    Stripe::Checkout::Session.create({
                                       customer: find_or_create_stripe_customer,
                                       customer_update: {
                                         name: 'auto',
                                         address: 'auto'
                                       },
                                       billing_address_collection: 'required',
                                       payment_method_types: ['card'],
                                       line_items: @formatted_items,
                                       mode: 'payment',
                                       success_url: success_url,
                                       cancel_url: cancel_url,
                                       locale: I18n.locale.to_s,
                                       submit_type: 'pay',
                                       metadata: @options[:metadata],
                                       tax_id_collection: {
                                         enabled: true
                                       },
                                       payment_intent_data: {
                                         application_fee_amount: ApplicationFeeCalculator.call(
                                           @shop,
                                           total_amount
                                         )
                                       }
                                     }, { stripe_account: @account.stripe_account['id'] })
  end

  private

  def find_or_create_stripe_customer
    find_or_create_service = StripeFindOrCreateCustomerService.new(@user)
    find_or_create_service.perform
  end

  def build_cart_item(item)
    {
      product: Product.find(item[:product_id]),
      session: Session.find(item[:session_id])
    }
  end

  def build_options(user, cart_items)
    {
      user_email: user.email,
      currency: @shop.currency,
      line_items:
        cart_items.map do |cart_item|
          {
            product_name: cart_item[:session].program.yunoo_title,
            product_image_url: image_cover_url(cart_item),
            amount: cart_item[:product].price_cents,
            quantity: 1
          }
        end,
      host: app_host,
      metadata: {
        user_locale: I18n.locale,
        shop_id: @shop.id,
        user_id: user.id,
        product_ids: cart_items.map do |item|
          item[:product].id
        end.join(', '),
        session_ids: cart_items.map do |item|
          item[:session].id
        end.join(', ')
      }
    }
  end

  def success_url
    Rails
      .application
      .routes
      .url_helpers
      .thank_you_url(
        locale: I18n.locale,
        host: @options[:host],
        product_title: @cart_items.first[:product].item.yunoo_title,
        product_category: @cart_items.first[:product].item.skills.first.name,
        product_price: @cart_items.first[:product].price.to_i,
        transaction_id: Time.now.to_i
      )
  end

  def cancel_url
    return cart_url(locale: I18n.locale, host: @options[:host]) if @checkout_type == :cart

    program = Product.find(@options[:metadata][:product_ids]).item
    program_url(
      program.id,
      locale: I18n.locale,
      host: @options[:host]
    )
  end

  def total_amount
    @formatted_items.reduce(0) do |total, item|
      total + item[:price_data][:unit_amount] * item[:quantity]
    end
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
        dynamic_tax_rates: @tax_rate_ids,
        quantity: line_item[:quantity]
      }
    end
  end

  def app_host
    port = Rails.env.development? ? ':3000' : nil
    "#{@user.account.subdomain}.#{@user.account.domain}#{port}"
  end

  def image_cover_url(cart_item)
    program = cart_item[:product].item
    program.image_cover.attached? ? program.image_cover.service_url : Program::DEFAULT_IMG_COVER
  end
end
